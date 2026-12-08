import Foundation

public struct Carrier: Codable, Sendable, Equatable {
    public var id: String?
    public var name: String?
    public var logoUrl: String?
    public var phone: String?
    public var availableServices: [String]?

    public init(id: String? = nil, name: String? = nil, logoUrl: String? = nil, phone: String? = nil,
        availableServices: [String]? = nil) {
        self.id = id
        self.name = name
        self.logoUrl = logoUrl
        self.phone = phone
        self.availableServices = availableServices
    }

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case logoUrl = "logo_url"
        case phone
        case availableServices = "available_services"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.string(.id)
        name = c.string(.name)
        logoUrl = c.string(.logoUrl)
        phone = c.string(.phone)
        availableServices = c.list(.availableServices)
    }
}

public struct CarrierService: Codable, Sendable, Equatable {
    public var id: String?
    public var carrierId: String?
    public var name: String?
    /// Hours.
    public var deliveryTime: Int?
    public var description: String?
    public var rateEndpointAvailable: Bool?
    public var conditions: CarrierServiceConditions?

    public init(id: String? = nil, carrierId: String? = nil, name: String? = nil, deliveryTime: Int? = nil,
        description: String? = nil, rateEndpointAvailable: Bool? = nil, conditions: CarrierServiceConditions? = nil) {
        self.id = id
        self.carrierId = carrierId
        self.name = name
        self.deliveryTime = deliveryTime
        self.description = description
        self.rateEndpointAvailable = rateEndpointAvailable
        self.conditions = conditions
    }

    enum CodingKeys: String, CodingKey {
        case id
        case carrierId = "carrier_id"
        case name
        case deliveryTime = "delivery_time"
        case description
        case rateEndpointAvailable = "rate_endpoint_available"
        case conditions
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.string(.id)
        carrierId = c.string(.carrierId)
        name = c.string(.name)
        deliveryTime = c.int(.deliveryTime)
        description = c.string(.description)
        rateEndpointAvailable = c.bool(.rateEndpointAvailable)
        conditions = c.object(.conditions)
    }
}

public struct CarrierServiceConditions: Codable, Sendable, Equatable {
    public var desi: DesiRange?
    /// Supported locations, as raw JSON.
    public var location: [JSONValue]?

    public init(desi: DesiRange? = nil, location: [JSONValue]? = nil) {
        self.desi = desi
        self.location = location
    }

    enum CodingKeys: String, CodingKey {
        case desi
        case location
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        desi = c.object(.desi)
        location = c.list(.location)
    }
}

public struct DesiRange: Codable, Sendable, Equatable {
    public var min: Double?
    public var max: Double?

    public init(min: Double? = nil, max: Double? = nil) {
        self.min = min
        self.max = max
    }

    enum CodingKeys: String, CodingKey {
        case min
        case max
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        min = c.double(.min)
        max = c.double(.max)
    }
}

public struct CarrierAccountService: Codable, Sendable, Equatable {
    public var id: String?
    public var currency: String?
    public var labelSupport: Bool?
    public var returnSupport: Bool?
    public var paymentType: PaymentTypeSupport?
    /// Surcharge brackets, excluding VAT.
    public var heavyLoadFees: [HeavyLoadFee]?

    public init(id: String? = nil, currency: String? = nil, labelSupport: Bool? = nil, returnSupport: Bool? = nil,
        paymentType: PaymentTypeSupport? = nil, heavyLoadFees: [HeavyLoadFee]? = nil) {
        self.id = id
        self.currency = currency
        self.labelSupport = labelSupport
        self.returnSupport = returnSupport
        self.paymentType = paymentType
        self.heavyLoadFees = heavyLoadFees
    }

    enum CodingKeys: String, CodingKey {
        case id
        case currency
        case labelSupport = "label_support"
        case returnSupport = "return_support"
        case paymentType = "payment_type"
        case heavyLoadFees = "heavy_load_fees"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.string(.id)
        currency = c.string(.currency)
        labelSupport = c.bool(.labelSupport)
        returnSupport = c.bool(.returnSupport)
        paymentType = c.object(.paymentType)
        heavyLoadFees = c.list(.heavyLoadFees)
    }
}

public struct HeavyLoadFee: Codable, Sendable, Equatable {
    public var minKg: Double?
    public var maxKg: Double?
    public var minDesi: Double?
    public var maxDesi: Double?
    public var price: Double?

    public init(minKg: Double? = nil, maxKg: Double? = nil, minDesi: Double? = nil, maxDesi: Double? = nil,
        price: Double? = nil) {
        self.minKg = minKg
        self.maxKg = maxKg
        self.minDesi = minDesi
        self.maxDesi = maxDesi
        self.price = price
    }

    enum CodingKeys: String, CodingKey {
        case minKg = "min_kg"
        case maxKg = "max_kg"
        case minDesi = "min_desi"
        case maxDesi = "max_desi"
        case price
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        minKg = c.double(.minKg)
        maxKg = c.double(.maxKg)
        minDesi = c.double(.minDesi)
        maxDesi = c.double(.maxDesi)
        price = c.double(.price)
    }
}

public struct CarrierAccount: Codable, Sendable, Equatable {
    public var id: String?
    public var userId: String?
    /// See ``Provider``.
    public var provider: String?
    public var carrierId: String?
    public var description: String?
    public var warehouseId: String?
    /// Active or passive.
    public var status: String?
    public var settings: CarrierAccountSettings?
    public var carrierServices: [CarrierAccountService]?
    public var createdAt: Date?
    public var updatedAt: Date?
    public var deletedAt: Date?

    public init(id: String? = nil, userId: String? = nil, provider: String? = nil, carrierId: String? = nil,
        description: String? = nil, warehouseId: String? = nil, status: String? = nil,
        settings: CarrierAccountSettings? = nil, carrierServices: [CarrierAccountService]? = nil,
        createdAt: Date? = nil, updatedAt: Date? = nil, deletedAt: Date? = nil) {
        self.id = id
        self.userId = userId
        self.provider = provider
        self.carrierId = carrierId
        self.description = description
        self.warehouseId = warehouseId
        self.status = status
        self.settings = settings
        self.carrierServices = carrierServices
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.deletedAt = deletedAt
    }

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case provider
        case carrierId = "carrier_id"
        case description
        case warehouseId = "warehouse_id"
        case status
        case settings
        case carrierServices = "carrier_services"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case deletedAt = "deleted_at"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.string(.id)
        userId = c.string(.userId)
        provider = c.string(.provider)
        carrierId = c.string(.carrierId)
        description = c.string(.description)
        warehouseId = c.string(.warehouseId)
        status = c.string(.status)
        settings = c.object(.settings)
        carrierServices = c.list(.carrierServices)
        createdAt = c.date(.createdAt)
        updatedAt = c.date(.updatedAt)
        deletedAt = c.date(.deletedAt)
    }
}

public struct CarrierAccountSettings: Codable, Sendable, Equatable {
    public var isMarketplace: Bool?
    public var denominator: Double?
    public var label: LabelSettings?

    public init(isMarketplace: Bool? = nil, denominator: Double? = nil, label: LabelSettings? = nil) {
        self.isMarketplace = isMarketplace
        self.denominator = denominator
        self.label = label
    }

    enum CodingKeys: String, CodingKey {
        case isMarketplace = "is_marketplace"
        case denominator
        case label
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        isMarketplace = c.bool(.isMarketplace)
        denominator = c.double(.denominator)
        label = c.object(.label)
    }
}

public struct LabelSettings: Codable, Sendable, Equatable {
    public var size: String?
    /// Free text printed on the label.
    public var note: String?

    public init(size: String? = nil, note: String? = nil) {
        self.size = size
        self.note = note
    }

    enum CodingKeys: String, CodingKey {
        case size
        case note
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        size = c.string(.size)
        note = c.string(.note)
    }
}
