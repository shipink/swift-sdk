import Foundation

public struct Company: Codable, Sendable, Equatable {
    public var name: String?
    public var taxId: String?
    public var taxOffice: String?

    public init(name: String? = nil, taxId: String? = nil, taxOffice: String? = nil) {
        self.name = name
        self.taxId = taxId
        self.taxOffice = taxOffice
    }

    enum CodingKeys: String, CodingKey {
        case name
        case taxId = "tax_id"
        case taxOffice = "tax_office"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = c.string(.name)
        taxId = c.string(.taxId)
        taxOffice = c.string(.taxOffice)
    }
}

/// The body of POST /warehouses (name, person name, phone and address required) and PUT /warehouses/{id} (null fields are not sent).
public struct WarehouseRequest: Codable, Sendable, Equatable {
    public var name: String?
    public var personName: String?
    public var company: Company?
    public var phone: Phone?
    public var email: Email?
    public var address: Address?

    public init(name: String? = nil, personName: String? = nil, company: Company? = nil, phone: Phone? = nil,
        email: Email? = nil, address: Address? = nil) {
        self.name = name
        self.personName = personName
        self.company = company
        self.phone = phone
        self.email = email
        self.address = address
    }

    enum CodingKeys: String, CodingKey {
        case name
        case personName = "person_name"
        case company
        case phone
        case email
        case address
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = c.string(.name)
        personName = c.string(.personName)
        company = c.object(.company)
        phone = c.object(.phone)
        email = c.object(.email)
        address = c.object(.address)
    }
}

/// A sender address.
public struct Warehouse: Codable, Sendable, Equatable {
    public var id: String?
    public var userId: String?
    public var name: String?
    public var personName: String?
    public var company: Company?
    public var phone: Phone?
    public var email: Email?
    public var address: Address?
    public var isDefault: Bool?
    public var createdAt: Date?
    public var updatedAt: Date?
    public var deletedAt: Date?

    public init(id: String? = nil, userId: String? = nil, name: String? = nil, personName: String? = nil,
        company: Company? = nil, phone: Phone? = nil, email: Email? = nil, address: Address? = nil,
        isDefault: Bool? = nil, createdAt: Date? = nil, updatedAt: Date? = nil, deletedAt: Date? = nil) {
        self.id = id
        self.userId = userId
        self.name = name
        self.personName = personName
        self.company = company
        self.phone = phone
        self.email = email
        self.address = address
        self.isDefault = isDefault
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.deletedAt = deletedAt
    }

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case name
        case personName = "person_name"
        case company
        case phone
        case email
        case address
        case isDefault = "default"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case deletedAt = "deleted_at"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.string(.id)
        userId = c.string(.userId)
        name = c.string(.name)
        personName = c.string(.personName)
        company = c.object(.company)
        phone = c.object(.phone)
        email = c.object(.email)
        address = c.object(.address)
        isDefault = c.bool(.isDefault)
        createdAt = c.date(.createdAt)
        updatedAt = c.date(.updatedAt)
        deletedAt = c.date(.deletedAt)
    }
}
