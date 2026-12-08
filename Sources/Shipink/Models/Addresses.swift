import Foundation

public struct AddressBilling: Codable, Sendable, Equatable {
    public var name: String?
    public var surname: String?
    public var phone: String?
    public var email: String?
    public var taxId: String?
    public var company: String?
    public var externalId: String?
    public var address: Address?

    public init(name: String? = nil, surname: String? = nil, phone: String? = nil, email: String? = nil,
        taxId: String? = nil, company: String? = nil, externalId: String? = nil, address: Address? = nil) {
        self.name = name
        self.surname = surname
        self.phone = phone
        self.email = email
        self.taxId = taxId
        self.company = company
        self.externalId = externalId
        self.address = address
    }

    enum CodingKeys: String, CodingKey {
        case name
        case surname
        case phone
        case email
        case taxId = "tax_id"
        case company
        case externalId = "external_id"
        case address
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = c.string(.name)
        surname = c.string(.surname)
        phone = c.string(.phone)
        email = c.string(.email)
        taxId = c.string(.taxId)
        company = c.string(.company)
        externalId = c.string(.externalId)
        address = c.object(.address)
    }
}

public struct AddressBookEntry: Codable, Sendable, Equatable {
    public var id: String?
    public var userId: String?
    public var name: String?
    public var company: String?
    public var taxId: String?
    public var salesChannelCustomerId: String?
    public var phone: Phone?
    public var email: Email?
    public var address: Address?
    public var billing: AddressBilling?

    public init(id: String? = nil, userId: String? = nil, name: String? = nil, company: String? = nil,
        taxId: String? = nil, salesChannelCustomerId: String? = nil, phone: Phone? = nil, email: Email? = nil,
        address: Address? = nil, billing: AddressBilling? = nil) {
        self.id = id
        self.userId = userId
        self.name = name
        self.company = company
        self.taxId = taxId
        self.salesChannelCustomerId = salesChannelCustomerId
        self.phone = phone
        self.email = email
        self.address = address
        self.billing = billing
    }

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case name
        case company
        case taxId = "tax_id"
        case salesChannelCustomerId = "sales_channel_customer_id"
        case phone
        case email
        case address
        case billing
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.string(.id)
        userId = c.string(.userId)
        name = c.string(.name)
        company = c.string(.company)
        taxId = c.string(.taxId)
        salesChannelCustomerId = c.string(.salesChannelCustomerId)
        phone = c.object(.phone)
        email = c.object(.email)
        address = c.object(.address)
        billing = c.object(.billing)
    }
}

/// The body of POST /addresses and PUT /addresses/{id}. Creating needs a name and an address with street, city, state and country code. On update, fields left null are not changed.
public struct AddressBookRequest: Codable, Sendable, Equatable {
    public var name: String?
    public var company: String?
    public var taxId: String?
    public var salesChannelCustomerId: String?
    public var phone: Phone?
    public var email: Email?
    public var address: Address?
    public var billing: AddressBilling?

    public init(name: String? = nil, company: String? = nil, taxId: String? = nil,
        salesChannelCustomerId: String? = nil, phone: Phone? = nil, email: Email? = nil, address: Address? = nil,
        billing: AddressBilling? = nil) {
        self.name = name
        self.company = company
        self.taxId = taxId
        self.salesChannelCustomerId = salesChannelCustomerId
        self.phone = phone
        self.email = email
        self.address = address
        self.billing = billing
    }

    enum CodingKeys: String, CodingKey {
        case name
        case company
        case taxId = "tax_id"
        case salesChannelCustomerId = "sales_channel_customer_id"
        case phone
        case email
        case address
        case billing
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = c.string(.name)
        company = c.string(.company)
        taxId = c.string(.taxId)
        salesChannelCustomerId = c.string(.salesChannelCustomerId)
        phone = c.object(.phone)
        email = c.object(.email)
        address = c.object(.address)
        billing = c.object(.billing)
    }
}
