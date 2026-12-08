import Foundation
import XCTest

@testable import Shipink

/// Stands in for the network: records what was sent and answers from a closure.
final class FakeAPI: HTTPSender, @unchecked Sendable {
    struct Call: Sendable {
        let method: String
        /// Path and query, as sent.
        let path: String
        let headers: [String: String]
        let body: String
        let timeout: TimeInterval

        var json: JSONValue? { try? JSONDecoder().decode(JSONValue.self, from: Data(body.utf8)) }
    }

    typealias Answer = (status: Int, body: String)
    /// The call and its number among the calls of its kind, from 0.
    typealias Route = @Sendable (Call, Int) throws -> Answer

    static let base = "https://api.test"

    private let lock = NSLock()
    private var apiCalls: [Call] = []
    private var logins: [Call] = []
    private let route: Route
    private var tokenRoute: Route = { _, number in
        (200, #"{"access_token":"t\#(number + 1)","refresh_token":"r\#(number + 1)","expires_in":300}"#)
    }
    private var tokenDelay: UInt64 = 0

    init(_ route: @escaping Route = { _, _ in (200, "{}") }) {
        self.route = route
    }

    /// Every call but those to /token.
    var calls: [Call] { sync { apiCalls } }
    var tokenCalls: [Call] { sync { logins } }

    func onToken(delayNanoseconds: UInt64 = 0, _ route: Route? = nil) {
        sync {
            tokenDelay = delayNanoseconds
            if let route { tokenRoute = route }
        }
    }

    func send(_ request: HTTPRequest, timeout: TimeInterval) async throws -> HTTPResponse {
        let call = Call(
            method: request.method, path: String(request.url.absoluteString.dropFirst(Self.base.count)),
            headers: request.headers, body: request.body.map { String(decoding: $0, as: UTF8.self) } ?? "",
            timeout: timeout)
        let isToken = call.path == "/token"
        let (number, handler, delay): (Int, Route, UInt64) = sync {
            if isToken {
                logins.append(call)
                return (logins.count - 1, tokenRoute, tokenDelay)
            }
            apiCalls.append(call)
            return (apiCalls.count - 1, route, 0)
        }
        if delay > 0 { try await Task.sleep(nanoseconds: delay) }
        let answer = try handler(call, number)
        return HTTPResponse(status: answer.status, body: Data(answer.body.utf8))
    }

    private func sync<T>(_ body: () -> T) -> T {
        lock.lock()
        defer { lock.unlock() }
        return body()
    }
}

final class TestClock: @unchecked Sendable {
    private let lock = NSLock()
    private var current = Date(timeIntervalSince1970: 1_700_000_000)

    var now: Date {
        lock.lock()
        defer { lock.unlock() }
        return current
    }

    func advance(_ seconds: TimeInterval) {
        lock.lock()
        current += seconds
        lock.unlock()
    }
}

final class Sleeps: @unchecked Sendable {
    private let lock = NSLock()
    private var recorded: [TimeInterval] = []

    var all: [TimeInterval] {
        lock.lock()
        defer { lock.unlock() }
        return recorded
    }

    func add(_ seconds: TimeInterval) {
        lock.lock()
        recorded.append(seconds)
        lock.unlock()
    }
}

final class MemoryStore: TokenStore, @unchecked Sendable {
    private let lock = NSLock()
    private var tokens: [String: StoredToken] = [:]
    private var saveCount = 0

    var saved: [String: StoredToken] {
        lock.lock()
        defer { lock.unlock() }
        return tokens
    }

    var saves: Int {
        lock.lock()
        defer { lock.unlock() }
        return saveCount
    }

    func put(_ token: StoredToken, key: String) {
        lock.lock()
        tokens[key] = token
        saveCount += 1
        lock.unlock()
    }

    func load(key: String) async throws -> StoredToken? { saved[key] }

    func save(_ token: StoredToken, key: String) async throws { put(token, key: key) }
}

struct BrokenStore: TokenStore {
    struct Failure: Error {}

    func load(key: String) async throws -> StoredToken? { throw Failure() }
    func save(_ token: StoredToken, key: String) async throws { throw Failure() }
}

struct Harness {
    let api: FakeAPI
    let clock = TestClock()
    let sleeps = Sleeps()
    let client: ShipinkClient

    init(
        username: String = "user@example.com", password: String = "secret", store: (any TokenStore)? = nil,
        _ route: @escaping FakeAPI.Route = { _, _ in (200, "{}") }
    ) {
        let api = FakeAPI(route)
        let clock = self.clock
        let sleeps = self.sleeps
        self.api = api
        client = ShipinkClient(
            transport: Transport(
                baseURL: FakeAPI.base + "/", username: username, password: password, timeout: 30,
                shipmentTimeout: 60, maxRetries: 2, sender: api, store: store, clock: { clock.now },
                sleep: { sleeps.add($0) }))
    }
}

/// The API's wrapper around an answer.
func wrapped(_ data: String, total: Int? = nil) -> String {
    let meta = total.map { #"{"status":200,"total":\#($0)}"# } ?? #"{"status":200}"#
    return #"{"success":true,"meta":\#(meta),"data":\#(data)}"#
}

func failure(_ status: Int, code: String, message: String = "Failed.", details: String = "[]") -> FakeAPI.Answer {
    (
        status,
        #"{"success":false,"meta":{"status":\#(status),"code":"\#(code)","message":"\#(message)","details":\#(details)},"data":null}"#
    )
}

/// Runs `body`, which must throw a `ShipinkError`, and returns it.
func thrown<T>(
    file: StaticString = #filePath, line: UInt = #line, _ body: () async throws -> T
) async -> ShipinkError? {
    do {
        _ = try await body()
        XCTFail("Nothing was thrown.", file: file, line: line)
    } catch let error as ShipinkError {
        return error
    } catch {
        XCTFail("Not a ShipinkError: \(error)", file: file, line: line)
    }
    return nil
}
