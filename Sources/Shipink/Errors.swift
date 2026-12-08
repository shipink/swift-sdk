import Foundation

/// What every call of the SDK throws.
public enum ShipinkError: Error, Sendable, Equatable {
    /// The API answered with an error.
    case api(ShipinkAPIError)
    /// The username and password, or the token, were turned down.
    case authentication(ShipinkAPIError)
    /// No answer within the time limit. The call may still have reached Shipink.
    case timeout(String)
    /// Shipink could not be reached.
    case connection(String)
    /// The call was not sent because an argument is wrong.
    case invalidArgument(String)

    /// The API's answer, for `.api` and `.authentication`.
    public var apiError: ShipinkAPIError? {
        switch self {
        case .api(let error), .authentication(let error): return error
        default: return nil
        }
    }

    /// The API's error code (see ``ErrorCode``), when there is one.
    public var code: String? { apiError?.code }

    public var message: String {
        switch self {
        case .api(let error), .authentication(let error): return error.message
        case .timeout(let message), .connection(let message), .invalidArgument(let message): return message
        }
    }
}

extension ShipinkError: LocalizedError, CustomStringConvertible {
    public var errorDescription: String? { description }

    public var description: String {
        if let error = apiError { return error.description }
        return message
    }
}

/// An error answer of the API.
public struct ShipinkAPIError: Sendable, Equatable, CustomStringConvertible {
    /// The HTTP status.
    public let status: Int
    /// See ``ErrorCode``.
    public let code: String?
    public let message: String
    /// Which fields were wrong, for `INVALID_INPUT`.
    public let details: [ErrorDetail]
    /// The start of the raw answer.
    public let body: String?

    public init(status: Int, code: String?, message: String, details: [ErrorDetail] = [], body: String? = nil) {
        self.status = status
        self.code = code
        self.message = message
        self.details = details
        self.body = body
    }

    /// True when the same call may work a moment later. The SDK has already retried it.
    public var isRetryable: Bool {
        code == ErrorCode.carrierUnavailable || code == ErrorCode.shipmentCarrierRequestTimeout
    }

    /// What the carrier itself said, when the carrier turned the shipment down.
    public var carrierError: String? {
        details.first { $0.field == "carrier_error" }?.error
    }

    public var description: String {
        var text = "Shipink \(status)"
        if let code { text += " \(code)" }
        text += ": \(message)"
        for detail in details { text += " [\(detail.field): \(detail.error)]" }
        return text
    }
}

public struct ErrorDetail: Sendable, Equatable {
    public let field: String
    public let error: String

    public init(field: String, error: String) {
        self.field = field
        self.error = error
    }
}

/// The error codes worth handling.
public enum ErrorCode {
    public static let invalidInput = "INVALID_INPUT"
    public static let notFound = "NOT_FOUND"
    public static let credentialsInvalid = "CREDENTIALS_INVALID"
    public static let carrierUnavailable = "CARRIER_UNAVAILABLE"
    public static let shipmentCarrierRequestTimeout = "SHIPMENT_CARRIER_REQUEST_TIMEOUT"
}
