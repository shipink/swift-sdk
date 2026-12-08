import Foundation

let sdkVersion = "0.1.0"

/// Builds and sends one HTTP request.
struct Wire: Sendable {
    let baseURL: String
    let sender: any HTTPSender

    func roundTrip(
        _ method: String, _ path: String, access: String?, payload: Data?, limit: TimeInterval, language: String?
    ) async throws -> HTTPResponse {
        guard let url = URL(string: baseURL + path) else {
            throw ShipinkError.invalidArgument("Shipink: \(baseURL + path) is not a URL.")
        }
        var headers = ["Accept": "application/json", "User-Agent": "shipink-swift/\(sdkVersion)"]
        if payload != nil { headers["Content-Type"] = "application/json" }
        if let access { headers["Authorization"] = "Bearer \(access)" }
        if let language, !language.isEmpty { headers["X-Language"] = language }

        do {
            return try await sender.send(
                HTTPRequest(method: method, url: url, headers: headers, body: payload), timeout: limit)
        } catch ShipinkError.timeout {
            throw ShipinkError.timeout("Shipink did not answer \(method) \(path) within \(Self.seconds(limit)) s.")
        } catch ShipinkError.connection(let reason) {
            throw ShipinkError.connection("Shipink could not be reached (\(method) \(path)): \(reason)")
        }
    }

    private static func seconds(_ value: TimeInterval) -> String {
        value.rounded() == value ? String(Int(value)) : String(value)
    }
}

/// Everything between a resource method and the wire: token, time limit, retries, decoding.
final class Transport: Sendable {
    let shipmentTimeout: TimeInterval

    private let wire: Wire
    private let tokens: TokenProvider
    private let timeout: TimeInterval
    private let maxRetries: Int
    private let sleep: @Sendable (TimeInterval) async throws -> Void
    /// What is wrong with the options, told at the first call.
    private let misuse: String?

    init(
        baseURL: String, username: String, password: String, timeout: TimeInterval, shipmentTimeout: TimeInterval,
        maxRetries: Int, sender: any HTTPSender, store: (any TokenStore)?,
        clock: @escaping @Sendable () -> Date = { Date() },
        sleep: @escaping @Sendable (TimeInterval) async throws -> Void = { seconds in
            try await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
        }
    ) {
        var base = baseURL
        while base.hasSuffix("/") { base.removeLast() }

        if username.isEmpty {
            misuse = "Shipink: a username is required."
        } else if password.isEmpty {
            misuse = "Shipink: a password is required."
        } else if !(timeout > 0) || !(shipmentTimeout > 0) {
            misuse = "Shipink: a time limit must be above zero."
        } else if maxRetries < 0 {
            misuse = "Shipink: maxRetries cannot be negative."
        } else {
            misuse = nil
        }

        wire = Wire(baseURL: base, sender: sender)
        tokens = TokenProvider(
            wire: wire, username: username, password: password, timeout: timeout, store: store,
            storeKey: "shipink-" + Self.hash(base + "|" + username), clock: clock)
        self.timeout = timeout
        self.shipmentTimeout = shipmentTimeout
        self.maxRetries = maxRetries
        self.sleep = sleep
    }

    // MARK: What the resources call

    /// For calls that must return an object.
    func one<T: Decodable>(
        _ method: String, _ path: String, body: Data? = nil, timeout: TimeInterval? = nil, language: String? = nil
    ) async throws -> T {
        let (data, _) = try await send(T.self, method, path, body: body, timeout: timeout, language: language)
        guard let data else {
            throw ShipinkError.api(
                ShipinkAPIError(status: 200, code: nil, message: "Shipink answered \(path) without data."))
        }
        return data
    }

    func list<T: Decodable>(_ method: String, _ path: String, body: Data? = nil) async throws -> [T] {
        let (data, _) = try await send(LenientArray<T>.self, method, path, body: body)
        return data?.items ?? []
    }

    func delete(_ path: String) async throws {
        _ = try await send(Ignored.self, "DELETE", path)
    }

    func page<T: Decodable & Sendable>(
        _ path: String, page: Int, limit: Int, filter: [(String, String?)] = []
    ) async throws -> Page<T> {
        guard page >= 1 else { throw ShipinkError.invalidArgument("Shipink: pages start at 1.") }
        guard (1...100).contains(limit) else {
            throw ShipinkError.invalidArgument("Shipink: limit must be between 1 and 100.")
        }
        var query = "?page=\(page)&limit=\(limit)"
        for (name, value) in filter {
            if let value, !value.isEmpty { query += "&\(name)=\(Self.escape(value))" }
        }
        let (data, total) = try await send(LenientArray<T>.self, "GET", path + query)
        return Page(items: data?.items ?? [], total: total, page: page, limit: limit)
    }

    /// Walks every page, fetching each one when the loop reaches it.
    func all<T: Decodable & Sendable>(
        _ path: String, filter: [(String, String?)] = []
    ) -> AsyncThrowingStream<T, Error> {
        let pager = Pager<T> { number in
            try await self.page(path, page: number, limit: 100, filter: filter)
        }
        return AsyncThrowingStream(unfolding: { try await pager.next() })
    }

    static func id(_ path: String, _ value: String) throws -> String {
        guard !value.isEmpty else { throw ShipinkError.invalidArgument("Shipink: an id is required for \(path).") }
        return path + "/" + escape(value)
    }

    static func encode<Body: Encodable>(_ body: Body) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.withoutEscapingSlashes]
        encoder.dateEncodingStrategy = .custom { date, encoder in
            var container = encoder.singleValueContainer()
            try container.encode(Timestamp.format(date))
        }
        do {
            return try encoder.encode(body)
        } catch {
            throw ShipinkError.invalidArgument("Shipink: the request could not be encoded: \(error)")
        }
    }

    static func escape(_ value: String) -> String {
        value.addingPercentEncoding(withAllowedCharacters: unreserved) ?? value
    }

    private static let unreserved = CharacterSet(
        charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-._~")

    /// FNV-1a, so the store's key does not carry the username.
    private static func hash(_ text: String) -> String {
        var value: UInt64 = 0xcbf2_9ce4_8422_2325
        for byte in text.utf8 {
            value ^= UInt64(byte)
            value = value &* 0x0000_0100_0000_01b3
        }
        let hex = String(value, radix: 16)
        return String(repeating: "0", count: 16 - hex.count) + hex
    }

    // MARK: One API call

    /// The data and, for lists, the total.
    private func send<T: Decodable>(
        _ type: T.Type, _ method: String, _ path: String, body: Data? = nil, timeout: TimeInterval? = nil,
        language: String? = nil
    ) async throws -> (T?, Int?) {
        if let misuse { throw ShipinkError.invalidArgument(misuse) }
        let limit = timeout ?? self.timeout
        let isRead = method == "GET"
        var reauthenticated = false
        var attempt = 0

        while true {
            let access = try await tokens.token()

            let response: HTTPResponse
            do {
                response = try await wire.roundTrip(
                    method, path, access: access, payload: body, limit: limit, language: language)
            } catch ShipinkError.connection(let message) {
                // A read that failed on the network is always safe to repeat. A timeout is not repeated.
                if isRead, attempt < maxRetries {
                    try await pause(attempt)
                    attempt += 1
                    continue
                }
                throw ShipinkError.connection(message)
            }

            if response.status == 401, !reauthenticated {
                // The token was rejected before its time: get a new one and try once more.
                reauthenticated = true
                await tokens.invalidate(access)
                continue
            }

            let blank = Self.isBlank(response.body)
            // nil when the body is not JSON, as a gateway's error page.
            let envelope = blank ? nil : try? JSONDecoder().decode(Envelope<T>.self, from: response.body)
            let failed = envelope?.wrapped == true && envelope?.success == false

            if (200..<300).contains(response.status), !failed {
                guard let envelope else {
                    if blank { return (nil, nil) }
                    // A proxy's HTML page with a 200, for example.
                    throw ShipinkError.api(
                        ShipinkAPIError(
                            status: response.status, code: nil,
                            message: "Shipink answered \(path) with something that is not JSON.",
                            body: Self.snippet(response.body)))
                }
                return (envelope.data, envelope.meta?.total)
            }

            let error = ShipinkAPIError(
                status: response.status,
                code: envelope?.meta?.code ?? envelope?.error,
                message: envelope?.meta?.message ?? envelope?.message ?? envelope?.errorDescription
                    ?? "Shipink request failed with HTTP \(response.status).",
                details: envelope?.meta?.details ?? [],
                body: Self.snippet(response.body))
            let gateway = [502, 503, 504].contains(response.status)
            if attempt < maxRetries, error.isRetryable || (isRead && gateway) {
                try await pause(attempt)
                attempt += 1
                continue
            }
            throw ShipinkError.api(error)
        }
    }

    private func pause(_ attempt: Int) async throws {
        try await sleep(Double(1 << attempt))  // 1 s, 2 s, ...
    }

    static func isBlank(_ body: Data) -> Bool {
        let text = String(decoding: body.prefix(64), as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
        return text.isEmpty || (text == "null" && body.count <= 64)
    }

    static func snippet(_ body: Data) -> String? {
        body.isEmpty ? nil : String(decoding: body.prefix(2048), as: UTF8.self)
    }
}

/// Logs in once, keeps the token, and renews it shortly before it expires.
actor TokenProvider {
    private let wire: Wire
    private let username: String
    private let password: String
    private let timeout: TimeInterval
    private let store: (any TokenStore)?
    private let storeKey: String
    private let clock: @Sendable () -> Date

    private var access: String?
    private var refresh: String?
    private var expiresAt = Date.distantPast
    private var loaded = false
    private var renewing: Task<String, Error>?

    init(
        wire: Wire, username: String, password: String, timeout: TimeInterval, store: (any TokenStore)?,
        storeKey: String, clock: @escaping @Sendable () -> Date
    ) {
        self.wire = wire
        self.username = username
        self.password = password
        self.timeout = timeout
        self.store = store
        self.storeKey = storeKey
        self.clock = clock
    }

    func token() async throws -> String {
        if let current = usable() { return current }
        // Calls that arrive while a token is on its way wait for that one.
        if let renewing { return try await renewing.value }
        let task = Task { try await self.renew() }
        renewing = task
        defer { renewing = nil }
        return try await task.value
    }

    /// Called when the API rejected a token: the next call gets a new one.
    func invalidate(_ rejected: String) async {
        guard access == rejected else { return }  // another call has renewed it already
        access = nil
        expiresAt = .distantPast
        await keep()
    }

    private func usable() -> String? {
        if let access, clock() < expiresAt { return access }
        return nil
    }

    private func renew() async throws -> String {
        if !loaded {
            loaded = true
            if let store, let kept = try? await store.load(key: storeKey) {
                access = kept.accessToken
                refresh = kept.refreshToken
                expiresAt = kept.expiresAt
                if let current = usable() { return current }
            }
        }

        var token: TokenAnswer?
        if let offered = refresh {
            do {
                token = try await requestToken(["refresh_token": offered])
            } catch ShipinkError.authentication {
                refresh = nil  // the refresh token expired too: full login, and do not offer it again
            }
        }
        let granted: TokenAnswer
        if let token {
            granted = token
        } else {
            granted = try await requestToken(["username": username, "password": password])
        }

        let lifetime = granted.expiresIn.flatMap { $0 > 0 ? $0 : nil } ?? 300
        let margin = min(60, lifetime / 2)  // renew a little early
        let renewed = granted.access ?? ""
        access = renewed
        refresh = granted.refresh
        expiresAt = clock().addingTimeInterval(lifetime - margin)
        await keep()
        return renewed
    }

    private func keep() async {
        guard let store else { return }
        try? await store.save(
            StoredToken(accessToken: access, refreshToken: refresh, expiresAt: expiresAt), key: storeKey)
    }

    private func requestToken(_ payload: [String: String]) async throws -> TokenAnswer {
        let response = try await wire.roundTrip(
            "POST", "/token", access: nil, payload: try Transport.encode(payload), limit: timeout, language: nil)

        let answer = (try? JSONDecoder().decode(TokenAnswer.self, from: response.body)) ?? TokenAnswer()
        if (200..<300).contains(response.status), let access = answer.access, !access.isEmpty {
            return answer
        }

        // /token speaks OAuth: {"error": "invalid_grant", "error_description": "..."}.
        let error = ShipinkAPIError(
            status: response.status,
            code: answer.error ?? answer.meta?.code,
            message: answer.errorDescription ?? answer.meta?.message ?? answer.message
                ?? "Shipink login failed with HTTP \(response.status).",
            body: Transport.snippet(response.body))
        // Only these say the credentials were turned down. A 5xx or 429 says nothing about them.
        if [400, 401, 403].contains(response.status) { throw ShipinkError.authentication(error) }
        throw ShipinkError.api(error)
    }
}

/// Hands out the items of a list one by one and fetches the next page when it runs out.
private actor Pager<T: Sendable> {
    private let fetch: @Sendable (Int) async throws -> Page<T>
    private var items: [T] = []
    private var index = 0
    private var number = 1
    private var done = false

    init(fetch: @escaping @Sendable (Int) async throws -> Page<T>) {
        self.fetch = fetch
    }

    func next() async throws -> T? {
        while index >= items.count {
            if done { return nil }
            let page = try await fetch(number)
            number += 1
            items = page.items
            index = 0
            if page.items.isEmpty || !page.hasMore { done = true }
        }
        index += 1
        return items[index - 1]
    }
}

// MARK: The shapes of the answers

/// Answers are wrapped as {success, meta, data}. The docs show some of them unwrapped, so a body
/// that is not a wrapper is the data itself.
struct Envelope<T: Decodable>: Decodable {
    var wrapped = false
    var success: Bool?
    var meta: Meta?
    var data: T?
    var error: String?
    var message: String?
    var errorDescription: String?

    init(from decoder: Decoder) throws {
        if let fields = try? decoder.container(keyedBy: AnyKey.self) {
            error = fields.string("error")
            message = fields.string("message")
            errorDescription = fields.string("error_description")
            if fields.contains("success") || fields.contains("meta") || fields.contains("data") {
                wrapped = true
                success = fields.bool("success")
                meta = fields.object("meta")
                data = fields.object("data")
                return
            }
        }
        data = try? T(from: decoder)
    }
}

struct Meta: Decodable {
    var code: String?
    var message: String?
    var total: Int?
    var details: [ErrorDetail] = []

    init(from decoder: Decoder) throws {
        guard let fields = try? decoder.container(keyedBy: AnyKey.self) else { return }
        code = fields.string("code")
        message = fields.string("message")
        total = fields.int("total")
        let listed: [Detail] = fields.list("details") ?? []
        details = listed.map { ErrorDetail(field: $0.field, error: $0.error) }
    }

    private struct Detail: Decodable {
        var field = ""
        var error = ""

        init(from decoder: Decoder) throws {
            let fields = try decoder.container(keyedBy: AnyKey.self)
            field = fields.string("field") ?? ""
            error = fields.string("error") ?? ""
        }
    }
}

struct TokenAnswer: Decodable {
    var access: String?
    var refresh: String?
    var expiresIn: Double?
    var error: String?
    var errorDescription: String?
    var message: String?
    var meta: Meta?

    init() {}

    init(from decoder: Decoder) throws {
        guard let fields = try? decoder.container(keyedBy: AnyKey.self) else { return }
        error = fields.string("error")
        errorDescription = fields.string("error_description")
        message = fields.string("message")
        meta = fields.object("meta")
        let token = (try? fields.nestedContainer(keyedBy: AnyKey.self, forKey: "data")) ?? fields
        access = token.string("access_token")
        refresh = token.string("refresh_token")
        expiresIn = token.double("expires_in")
    }
}
