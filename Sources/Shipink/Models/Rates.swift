import Foundation

public struct RateRecipient: Codable, Sendable, Equatable {
    public var city: String?
    public var countryCode: String?
    public var state: String?
    public var stateCode: String?
    public var zip: String?

    public init(city: String? = nil, countryCode: String? = nil, state: String? = nil, stateCode: String? = nil,
        zip: String? = nil) {
        self.city = city
        self.countryCode = countryCode
        self.state = state
        self.stateCode = stateCode
        self.zip = zip
    }

    enum CodingKeys: String, CodingKey {
        case city
        case countryCode = "country_code"
        case state
        case stateCode = "state_code"
        case zip
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        city = c.string(.city)
        countryCode = c.string(.countryCode)
        state = c.string(.state)
        stateCode = c.string(.stateCode)
        zip = c.string(.zip)
    }
}

/// The body of POST /rates. Warehouse id, recipient and packages are required.
public struct RateRequest: Codable, Sendable, Equatable {
    /// List only the services that support these payment types; see ``PaymentType``.
    public var paymentType: [String]?
    public var packages: [Package]?
    /// A list in the API; put one recipient in it.
    public var recipient: [RateRecipient]?
    public var warehouseId: String?
    public var isReturn: Bool?
    /// International shipments only; see ``Incoterm``.
    public var incoterm: String?
    /// For marketplace orders (e.g. Trendyol).
    public var salesChannelAccountId: String?

    public init(paymentType: [String]? = nil, packages: [Package]? = nil, recipient: [RateRecipient]? = nil,
        warehouseId: String? = nil, isReturn: Bool? = nil, incoterm: String? = nil,
        salesChannelAccountId: String? = nil) {
        self.paymentType = paymentType
        self.packages = packages
        self.recipient = recipient
        self.warehouseId = warehouseId
        self.isReturn = isReturn
        self.incoterm = incoterm
        self.salesChannelAccountId = salesChannelAccountId
    }

    enum CodingKeys: String, CodingKey {
        case paymentType = "payment_type"
        case packages
        case recipient
        case warehouseId = "warehouse_id"
        case isReturn = "is_return"
        case incoterm
        case salesChannelAccountId = "sales_channel_account_id"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        paymentType = c.list(.paymentType)
        packages = c.list(.packages)
        recipient = c.list(.recipient)
        warehouseId = c.string(.warehouseId)
        isReturn = c.bool(.isReturn)
        incoterm = c.string(.incoterm)
        salesChannelAccountId = c.string(.salesChannelAccountId)
    }
}

public struct Rate: Codable, Sendable, Equatable {
    public var id: String?
    public var carrierId: String?
    /// Pass to ShipmentCreateRequest.
    public var carrierAccountId: String?
    public var carrierService: RateCarrierService?
    public var cheapest: Bool?
    public var fastest: Bool?
    /// The option the buyer chose at checkout.
    public var customerPreference: Bool?
    /// Label creation at this carrier is failing.
    public var carrierDegraded: Bool?

    public init(id: String? = nil, carrierId: String? = nil, carrierAccountId: String? = nil,
        carrierService: RateCarrierService? = nil, cheapest: Bool? = nil, fastest: Bool? = nil,
        customerPreference: Bool? = nil, carrierDegraded: Bool? = nil) {
        self.id = id
        self.carrierId = carrierId
        self.carrierAccountId = carrierAccountId
        self.carrierService = carrierService
        self.cheapest = cheapest
        self.fastest = fastest
        self.customerPreference = customerPreference
        self.carrierDegraded = carrierDegraded
    }

    /// False when the price is 0, which means "no price for this route", not free.
    public var hasPrice: Bool { (carrierService?.price ?? 0) > 0 }

    /// True for a Shipink agreement, which needs a card id on the shipment.
    public var requiresCard: Bool { carrierService?.provider == Provider.shipink }

    enum CodingKeys: String, CodingKey {
        case id
        case carrierId = "carrier_id"
        case carrierAccountId = "carrier_account_id"
        case carrierService = "carrier_service"
        case cheapest
        case fastest
        case customerPreference = "customer_preference"
        case carrierDegraded = "carrier_degraded"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.string(.id)
        carrierId = c.string(.carrierId)
        carrierAccountId = c.string(.carrierAccountId)
        carrierService = c.object(.carrierService)
        cheapest = c.bool(.cheapest)
        fastest = c.bool(.fastest)
        customerPreference = c.bool(.customerPreference)
        carrierDegraded = c.bool(.carrierDegraded)
    }
}

public struct RateCarrierService: Codable, Sendable, Equatable {
    /// Pass to ShipmentCreateRequest.carrierServiceId.
    public var id: String?
    public var name: String?
    /// Excluding VAT; 0 means no price for this route.
    public var price: Double?
    public var currency: String?
    /// Hours.
    public var deliveryTime: Int?
    /// See ``Provider``.
    public var provider: String?
    public var isMarketplace: Bool?
    /// Price in TRY, for USD/EUR-priced Shipink agreements.
    public var priceTry: Double?
    /// Debited from your Shipink balance; Shipink agreements only.
    public var charge: Double?
    /// Charge in TRY, for USD/EUR-priced Shipink agreements.
    public var chargeTry: Double?

    public init(id: String? = nil, name: String? = nil, price: Double? = nil, currency: String? = nil,
        deliveryTime: Int? = nil, provider: String? = nil, isMarketplace: Bool? = nil, priceTry: Double? = nil,
        charge: Double? = nil, chargeTry: Double? = nil) {
        self.id = id
        self.name = name
        self.price = price
        self.currency = currency
        self.deliveryTime = deliveryTime
        self.provider = provider
        self.isMarketplace = isMarketplace
        self.priceTry = priceTry
        self.charge = charge
        self.chargeTry = chargeTry
    }

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case price
        case currency
        case deliveryTime = "delivery_time"
        case provider
        case isMarketplace = "is_marketplace"
        case priceTry = "price_try"
        case charge
        case chargeTry = "charge_try"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.string(.id)
        name = c.string(.name)
        price = c.double(.price)
        currency = c.string(.currency)
        deliveryTime = c.int(.deliveryTime)
        provider = c.string(.provider)
        isMarketplace = c.bool(.isMarketplace)
        priceTry = c.double(.priceTry)
        charge = c.double(.charge)
        chargeTry = c.double(.chargeTry)
    }
}
