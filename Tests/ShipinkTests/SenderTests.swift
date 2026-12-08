import Foundation
import XCTest

@testable import Shipink

#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

#if canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#elseif canImport(Darwin)
import Darwin
#endif

/// A one-thread HTTP server on 127.0.0.1, enough to try the real sender.
final class MiniServer: @unchecked Sendable {
    let port: UInt16

    private let listener: Int32
    private let lock = NSLock()
    private var seen: [String] = []
    private let answer: @Sendable (String) -> (delay: TimeInterval, status: String, body: String)

    /// What was received: head and body of each request.
    var requests: [String] {
        lock.lock()
        defer { lock.unlock() }
        return seen
    }

    var base: URL { URL(string: "http://127.0.0.1:\(port)")! }

    init(_ answer: @escaping @Sendable (String) -> (delay: TimeInterval, status: String, body: String)) throws {
        self.answer = answer
        #if os(Linux)
        let listener = socket(AF_INET, Int32(SOCK_STREAM.rawValue), 0)
        #else
        let listener = socket(AF_INET, SOCK_STREAM, 0)
        #endif
        self.listener = listener
        var address = sockaddr_in()
        address.sin_family = sa_family_t(AF_INET)
        address.sin_addr.s_addr = inet_addr("127.0.0.1")
        var length = socklen_t(MemoryLayout<sockaddr_in>.size)
        let bound = withUnsafeMutablePointer(to: &address) { pointer in
            pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) { generic -> Bool in
                bind(listener, generic, length) == 0 && listen(listener, 16) == 0
                    && getsockname(listener, generic, &length) == 0
            }
        }
        guard listener >= 0, bound else { throw ShipinkError.connection("The test server could not start.") }
        port = UInt16(bigEndian: address.sin_port)

        Thread.detachNewThread { [self] in
            while true {
                let client = accept(listener, nil, nil)
                if client < 0 { return }
                serve(client)
            }
        }
    }

    private func serve(_ client: Int32) {
        var received: [UInt8] = []
        var buffer = [UInt8](repeating: 0, count: 4096)
        while true {
            let text = String(decoding: received, as: UTF8.self)
            if let headEnd = text.range(of: "\r\n\r\n") {
                let head = text[..<headEnd.lowerBound].lowercased()
                var expected = 0
                if let field = head.range(of: "content-length: ") {
                    expected = Int(head[field.upperBound...].prefix { $0.isNumber }) ?? 0
                }
                if text[headEnd.upperBound...].utf8.count >= expected { break }
            }
            let count = read(client, &buffer, buffer.count)
            if count <= 0 { break }
            received.append(contentsOf: buffer[0..<count])
        }
        let request = String(decoding: received, as: UTF8.self)
        lock.lock()
        seen.append(request)
        lock.unlock()

        let (delay, status, body) = answer(request)
        if delay > 0 { Thread.sleep(forTimeInterval: delay) }
        let response = Array(
            "HTTP/1.1 \(status)\r\nContent-Type: application/json\r\nContent-Length: \(body.utf8.count)\r\nConnection: close\r\n\r\n\(body)"
                .utf8)
        _ = response.withUnsafeBytes { write(client, $0.baseAddress, $0.count) }
        close(client)
    }
}

final class SenderTests: XCTestCase {
    private let sender = URLSessionSender(session: .shared)

    func testSendsTheRequestAndReadsTheAnswer() async throws {
        let server = try MiniServer { _ in (0, "201 Created", #"{"ok":true}"#) }
        let response = try await sender.send(
            HTTPRequest(
                method: "POST", url: server.base.appendingPathComponent("orders"),
                headers: ["Authorization": "Bearer t", "Content-Type": "application/json", "X-Language": "tr"],
                body: Data(#"{"note":"şş"}"#.utf8)),
            timeout: 5)

        XCTAssertEqual(response.status, 201)
        XCTAssertEqual(String(decoding: response.body, as: UTF8.self), #"{"ok":true}"#)
        let request = try XCTUnwrap(server.requests.first)
        XCTAssertTrue(request.hasPrefix("POST /orders HTTP/1.1\r\n"), request)
        XCTAssertTrue(request.contains("Authorization: Bearer t\r\n"), request)
        XCTAssertTrue(request.contains("X-Language: tr\r\n"), request)
        XCTAssertTrue(request.hasSuffix(#"{"note":"şş"}"#), request)
    }

    func testAnErrorStatusIsAnAnswerNotAFailure() async throws {
        let server = try MiniServer { _ in (0, "503 Service Unavailable", "busy") }
        let response = try await sender.send(
            HTTPRequest(method: "GET", url: server.base, headers: [:], body: nil), timeout: 5)
        XCTAssertEqual(response.status, 503)
        XCTAssertEqual(String(decoding: response.body, as: UTF8.self), "busy")
    }

    func testTheTimeLimitEndsASlowCall() async throws {
        let server = try MiniServer { _ in (3, "200 OK", "{}") }
        let started = Date()
        let error = await thrown {
            try await self.sender.send(
                HTTPRequest(method: "GET", url: server.base, headers: [:], body: nil), timeout: 0.4)
        }
        XCTAssertEqual(error, .timeout(""))
        let took = Date().timeIntervalSince(started)
        XCTAssertGreaterThan(took, 0.3)
        XCTAssertLessThan(took, 2)
    }

    func testAClosedPortIsAConnectionError() async throws {
        let error = await thrown {
            try await self.sender.send(
                HTTPRequest(method: "GET", url: URL(string: "http://127.0.0.1:1/")!, headers: [:], body: nil),
                timeout: 5)
        }
        guard case .connection = error else { return XCTFail("\(String(describing: error))") }
    }

    func testCancellingTheTaskEndsTheCall() async throws {
        let server = try MiniServer { _ in (3, "200 OK", "{}") }
        let sender = self.sender
        let started = Date()
        let task = Task {
            try await sender.send(HTTPRequest(method: "GET", url: server.base, headers: [:], body: nil), timeout: 10)
        }
        try await Task.sleep(nanoseconds: 300_000_000)
        task.cancel()
        do {
            _ = try await task.value
            XCTFail("The call was not cancelled.")
        } catch {
            XCTAssertTrue(error is CancellationError, "\(error)")
        }
        XCTAssertLessThan(Date().timeIntervalSince(started), 2)
    }

    func testTheClientWorksOverARealConnection() async throws {
        let server = try MiniServer { request in
            if request.hasPrefix("POST /token") {
                return (0, "200 OK", #"{"access_token":"live","refresh_token":"r","expires_in":300}"#)
            }
            if request.hasPrefix("GET /orders?page=1&limit=10"), request.contains("Authorization: Bearer live\r\n") {
                return (0, "200 OK", wrapped(#"[{"id":"o1","customer":{"name":"Ayşe"}}]"#, total: 1))
            }
            return (0, "404 Not Found", #"{"success":false,"meta":{"code":"NOT_FOUND","message":"No such thing."}}"#)
        }
        let shipink = ShipinkClient(username: "u", password: "p", baseURL: server.base, timeout: 5)

        let page = try await shipink.orders.list()
        XCTAssertEqual(page.items.first?.customer?.name, "Ayşe")
        XCTAssertEqual(page.total, 1)

        let error = await thrown { try await shipink.orders.get("missing") }
        XCTAssertEqual(error?.code, ErrorCode.notFound)
        XCTAssertEqual(error?.apiError?.status, 404)
        XCTAssertEqual(server.requests.filter { $0.hasPrefix("POST /token") }.count, 1)
    }
}
