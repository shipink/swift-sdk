import Foundation

/// A postal address. Street, city, state, zip and country code are required wherever an address is sent.
public struct Address: Codable, Sendable, Equatable {
    public var street: String?
    /// District, e.g. Maltepe.
    public var city: String?
    public var cityCode: String?
    /// Province, e.g. İstanbul.
    public var state: String?
    public var stateCode: String?
    public var zip: String?
    public var country: String?
    /// ISO 3166-1 alpha-2, e.g. TR.
    public var countryCode: String?
    public var taxId: String?
    public var externalId: String?
    /// Address validation status.
    public var status: String?

    public init(street: String? = nil, city: String? = nil, cityCode: String? = nil, state: String? = nil,
        stateCode: String? = nil, zip: String? = nil, country: String? = nil, countryCode: String? = nil,
        taxId: String? = nil, externalId: String? = nil, status: String? = nil) {
        self.street = street
        self.city = city
        self.cityCode = cityCode
        self.state = state
        self.stateCode = stateCode
        self.zip = zip
        self.country = country
        self.countryCode = countryCode
        self.taxId = taxId
        self.externalId = externalId
        self.status = status
    }

    enum CodingKeys: String, CodingKey {
        case street
        case city
        case cityCode = "city_code"
        case state
        case stateCode = "state_code"
        case zip
        case country
        case countryCode = "country_code"
        case taxId = "tax_id"
        case externalId = "external_id"
        case status
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        street = c.string(.street)
        city = c.string(.city)
        cityCode = c.string(.cityCode)
        state = c.string(.state)
        stateCode = c.string(.stateCode)
        zip = c.string(.zip)
        country = c.string(.country)
        countryCode = c.string(.countryCode)
        taxId = c.string(.taxId)
        externalId = c.string(.externalId)
        status = c.string(.status)
    }
}

public struct Email: Codable, Sendable, Equatable {
    public var main: String?
    public var work: String?

    public init(main: String? = nil, work: String? = nil) {
        self.main = main
        self.work = work
    }

    enum CodingKeys: String, CodingKey {
        case main
        case work
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        main = c.string(.main)
        work = c.string(.work)
    }
}

public struct Phone: Codable, Sendable, Equatable {
    /// With country code, e.g. 905321234567.
    public var main: String?
    public var work: String?
    public var cell: String?
    public var code: String?

    public init(main: String? = nil, work: String? = nil, cell: String? = nil, code: String? = nil) {
        self.main = main
        self.work = work
        self.cell = cell
        self.code = code
    }

    enum CodingKeys: String, CodingKey {
        case main
        case work
        case cell
        case code
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        main = c.string(.main)
        work = c.string(.work)
        cell = c.string(.cell)
        code = c.string(.code)
    }
}

public struct Dimensions: Codable, Sendable, Equatable {
    public var length: Double?
    public var width: Double?
    public var height: Double?

    public init(length: Double? = nil, width: Double? = nil, height: Double? = nil) {
        self.length = length
        self.width = width
        self.height = height
    }

    enum CodingKeys: String, CodingKey {
        case length
        case width
        case height
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        length = c.double(.length)
        width = c.double(.width)
        height = c.double(.height)
    }
}

/// One parcel. Weight and weight unit are required; send the dimensions too, because volumetric weight usually decides the price.
public struct Package: Codable, Sendable, Equatable {
    public var weight: Double?
    /// Kg or lb.
    public var weightUnit: String?
    public var length: Double?
    public var width: Double?
    public var height: Double?
    /// Cm or in.
    public var dimensionUnit: String?

    public init(weight: Double? = nil, weightUnit: String? = nil, length: Double? = nil, width: Double? = nil,
        height: Double? = nil, dimensionUnit: String? = nil) {
        self.weight = weight
        self.weightUnit = weightUnit
        self.length = length
        self.width = width
        self.height = height
        self.dimensionUnit = dimensionUnit
    }

    /// A package in kilograms and centimetres.
    public static func of(weightKg: Double, lengthCm: Double, widthCm: Double, heightCm: Double) -> Package {
        Package(
            weight: weightKg, weightUnit: "kg", length: lengthCm, width: widthCm, height: heightCm,
            dimensionUnit: "cm")
    }

    enum CodingKeys: String, CodingKey {
        case weight
        case weightUnit = "weight_unit"
        case length
        case width
        case height
        case dimensionUnit = "dimension_unit"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        weight = c.double(.weight)
        weightUnit = c.string(.weightUnit)
        length = c.double(.length)
        width = c.double(.width)
        height = c.double(.height)
        dimensionUnit = c.string(.dimensionUnit)
    }
}

/// Which payment types a carrier service supports.
public struct PaymentTypeSupport: Codable, Sendable, Equatable {
    public var sender: Bool?
    public var recipient: Bool?
    public var codCash: Bool?
    public var codCredit: Bool?

    public init(sender: Bool? = nil, recipient: Bool? = nil, codCash: Bool? = nil, codCredit: Bool? = nil) {
        self.sender = sender
        self.recipient = recipient
        self.codCash = codCash
        self.codCredit = codCredit
    }

    enum CodingKeys: String, CodingKey {
        case sender
        case recipient
        case codCash = "cod_cash"
        case codCredit = "cod_credit"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        sender = c.bool(.sender)
        recipient = c.bool(.recipient)
        codCash = c.bool(.codCash)
        codCredit = c.bool(.codCredit)
    }
}
