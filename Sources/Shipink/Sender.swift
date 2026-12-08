import Foundation

#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

// Unchecked: Foundation on Linux did not mark URL and URLSession as Sendable before Swift 6.
struct HTTPRequest: @unchecked Sendable {
    var method: String
    var url: URL
    var headers: [String: String]
    var body: Data?
}

struct HTTPResponse: Sendable {
    var status: Int
    var body: Data
}

/// Sends one request. Throws `ShipinkError.timeout` when `timeout` passes before the whole answer
/// is in, `ShipinkError.connection` when the server cannot be reached.
protocol HTTPSender: Sendable {
    func send(_ request: HTTPRequest, timeout: TimeInterval) async throws -> HTTPResponse
}

struct URLSessionSender: HTTPSender, @unchecked Sendable {
    let session: URLSession

    func send(_ request: HTTPRequest, timeout: TimeInterval) async throws -> HTTPResponse {
        var urlRequest = URLRequest(url: request.url)
        urlRequest.httpMethod = request.method
        urlRequest.httpBody = request.body
        // Whole seconds: on Linux a fraction is cut off, and 0.5 s would become no time at all.
        // The exact limit is kept by the deadline below.
        urlRequest.timeoutInterval = max(1, timeout.rounded(.up))
        urlRequest.cachePolicy = .reloadIgnoringLocalCacheData
        for (name, value) in request.headers {
            urlRequest.setValue(value, forHTTPHeaderField: name)
        }

        let exchange = Exchange()
        return try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<HTTPResponse, Error>) in
                let task = session.dataTask(with: urlRequest) { data, response, error in
                    let timedOut = exchange.finish()
                    if let error {
                        let code = (error as? URLError)?.code
                        if timedOut || code == .timedOut {
                            continuation.resume(throwing: ShipinkError.timeout(""))
                        } else if code == .cancelled {
                            continuation.resume(throwing: CancellationError())
                        } else {
                            continuation.resume(throwing: ShipinkError.connection(error.localizedDescription))
                        }
                    } else if let http = response as? HTTPURLResponse {
                        continuation.resume(returning: HTTPResponse(status: http.statusCode, body: data ?? Data()))
                    } else {
                        continuation.resume(throwing: ShipinkError.connection("The answer was not HTTP."))
                    }
                }
                // URLSession's own timeout counts idle time. This one limits the whole exchange.
                exchange.start(task, timeout: timeout)
            }
        } onCancel: {
            exchange.cancel()
        }
    }
}

/// The running request and the clock that ends it.
private final class Exchange: @unchecked Sendable {
    private let lock = NSLock()
    private var task: URLSessionDataTask?
    private var deadline: DispatchWorkItem?
    private var cancelled = false
    private var timedOut = false
    private var finished = false

    func start(_ task: URLSessionDataTask, timeout: TimeInterval) {
        let deadline = DispatchWorkItem { [weak self] in self?.expire() }
        lock.lock()
        self.task = task
        self.deadline = deadline
        let cancelled = self.cancelled
        lock.unlock()

        task.resume()
        if cancelled {
            task.cancel()
        } else {
            DispatchQueue.global().asyncAfter(deadline: .now() + timeout, execute: deadline)
        }
    }

    /// Called when the answer or the failure is in. Returns whether the deadline ended it.
    func finish() -> Bool {
        lock.lock()
        defer { lock.unlock() }
        finished = true
        deadline?.cancel()
        deadline = nil
        task = nil
        return timedOut
    }

    func cancel() {
        lock.lock()
        cancelled = true
        let task = self.task
        lock.unlock()
        task?.cancel()
    }

    private func expire() {
        lock.lock()
        let task = finished ? nil : self.task
        if task != nil { timedOut = true }
        lock.unlock()
        task?.cancel()
    }
}
