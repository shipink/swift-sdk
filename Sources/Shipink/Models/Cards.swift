import Foundation

public struct Card: Codable, Sendable, Equatable {
    /// Pass as ShipmentCreateRequest.cardId on Shipink agreements.
    public var id: String?
    public var type: String?
    public var name: String?
    /// Masked.
    public var cardNumber: String?
    public var expireYear: String?
    public var expireMonth: String?
    public var holderName: String?
    public var isDefault: Bool?

    public init(id: String? = nil, type: String? = nil, name: String? = nil, cardNumber: String? = nil,
        expireYear: String? = nil, expireMonth: String? = nil, holderName: String? = nil, isDefault: Bool? = nil) {
        self.id = id
        self.type = type
        self.name = name
        self.cardNumber = cardNumber
        self.expireYear = expireYear
        self.expireMonth = expireMonth
        self.holderName = holderName
        self.isDefault = isDefault
    }

    enum CodingKeys: String, CodingKey {
        case id
        case type
        case name
        case cardNumber = "card_number"
        case expireYear = "expire_year"
        case expireMonth = "expire_month"
        case holderName = "holder_name"
        case isDefault = "default"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.string(.id)
        type = c.string(.type)
        name = c.string(.name)
        cardNumber = c.string(.cardNumber)
        expireYear = c.string(.expireYear)
        expireMonth = c.string(.expireMonth)
        holderName = c.string(.holderName)
        isDefault = c.bool(.isDefault)
    }
}
