import Foundation

/// Keeps the token between launches, so the app does not log in again each time it starts.
///
/// Without a store the token lives in memory only. A store that throws is ignored: the SDK
/// then logs in as if nothing was kept.
public protocol TokenStore: Sendable {
    /// The token kept under `key`, or nil.
    func load(key: String) async throws -> StoredToken?
    func save(_ token: StoredToken, key: String) async throws
}

public struct StoredToken: Codable, Sendable, Equatable {
    public var accessToken: String?
    public var refreshToken: String?
    public var expiresAt: Date

    public init(accessToken: String?, refreshToken: String?, expiresAt: Date) {
        self.accessToken = accessToken
        self.refreshToken = refreshToken
        self.expiresAt = expiresAt
    }
}
