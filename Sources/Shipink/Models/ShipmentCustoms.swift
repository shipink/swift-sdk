import Foundation

/// The customs data of a shipment.
public struct ShipmentCustoms: Codable, Sendable, Equatable {
    /// See ``Incoterm``.
    public var incoterm: String?
    /// Every other field, as the API sent it.
    public var other: [String: JSONValue]

    public init(incoterm: String? = nil, other: [String: JSONValue] = [:]) {
        self.incoterm = incoterm
        self.other = other
    }

    public init(from decoder: Decoder) throws {
        var all = try [String: JSONValue](from: decoder)
        incoterm = all.removeValue(forKey: "incoterm")?.stringValue
        other = all
    }

    public func encode(to encoder: Encoder) throws {
        var all = other
        if let incoterm { all["incoterm"] = .string(incoterm) }
        try all.encode(to: encoder)
    }
}
