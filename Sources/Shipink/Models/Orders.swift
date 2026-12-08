import Foundation

public struct SalesChannel: Codable, Sendable, Equatable {
    /// E.g. shopify.
    public var id: String?
    /// Your sales channel account.
    public var accountId: String?
    public var orderId: String?
    public var orderNumber: String?
    public var deliveryOption: String?
    public var name: String?
    public var url: String?
    public var logo: String?
    public var markAsPaid: Bool?
    public var brandColor: String?
    public var updatedAt: Date?
    public var useCarrierTrackingPage: Bool?
    public var useCarrierShipmentId: Bool?
    public var useCarrierShipmentIdLocked: Bool?
    public var isMarketplace: Bool?

    public init(id: String? = nil, accountId: String? = nil, orderId: String? = nil, orderNumber: String? = nil,
        deliveryOption: String? = nil, name: String? = nil, url: String? = nil, logo: String? = nil,
        markAsPaid: Bool? = nil, brandColor: String? = nil, updatedAt: Date? = nil,
        useCarrierTrackingPage: Bool? = nil, useCarrierShipmentId: Bool? = nil,
        useCarrierShipmentIdLocked: Bool? = nil, isMarketplace: Bool? = nil) {
        self.id = id
        self.accountId = accountId
        self.orderId = orderId
        self.orderNumber = orderNumber
        self.deliveryOption = deliveryOption
        self.name = name
        self.url = url
        self.logo = logo
        self.markAsPaid = markAsPaid
        self.brandColor = brandColor
        self.updatedAt = updatedAt
        self.useCarrierTrackingPage = useCarrierTrackingPage
        self.useCarrierShipmentId = useCarrierShipmentId
        self.useCarrierShipmentIdLocked = useCarrierShipmentIdLocked
        self.isMarketplace = isMarketplace
    }

    enum CodingKeys: String, CodingKey {
        case id
        case accountId = "account_id"
        case orderId = "order_id"
        case orderNumber = "order_number"
        case deliveryOption = "delivery_option"
        case name
        case url
        case logo
        case markAsPaid = "mark_as_paid"
        case brandColor = "brand_color"
        case updatedAt = "updated_at"
        case useCarrierTrackingPage = "use_carrier_tracking_page"
        case useCarrierShipmentId = "use_carrier_shipment_id"
        case useCarrierShipmentIdLocked = "use_carrier_shipment_id_locked"
        case isMarketplace = "is_marketplace"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.string(.id)
        accountId = c.string(.accountId)
        orderId = c.string(.orderId)
        orderNumber = c.string(.orderNumber)
        deliveryOption = c.string(.deliveryOption)
        name = c.string(.name)
        url = c.string(.url)
        logo = c.string(.logo)
        markAsPaid = c.bool(.markAsPaid)
        brandColor = c.string(.brandColor)
        updatedAt = c.date(.updatedAt)
        useCarrierTrackingPage = c.bool(.useCarrierTrackingPage)
        useCarrierShipmentId = c.bool(.useCarrierShipmentId)
        useCarrierShipmentIdLocked = c.bool(.useCarrierShipmentIdLocked)
        isMarketplace = c.bool(.isMarketplace)
    }
}

public struct Customer: Codable, Sendable, Equatable {
    public var id: String?
    public var name: String?
    public var company: String?
    public var taxId: String?
    public var taxOffice: String?
    public var email: Email?
    public var phone: Phone?
    public var address: Address?

    public init(id: String? = nil, name: String? = nil, company: String? = nil, taxId: String? = nil,
        taxOffice: String? = nil, email: Email? = nil, phone: Phone? = nil, address: Address? = nil) {
        self.id = id
        self.name = name
        self.company = company
        self.taxId = taxId
        self.taxOffice = taxOffice
        self.email = email
        self.phone = phone
        self.address = address
    }

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case company
        case taxId = "tax_id"
        case taxOffice = "tax_office"
        case email
        case phone
        case address
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.string(.id)
        name = c.string(.name)
        company = c.string(.company)
        taxId = c.string(.taxId)
        taxOffice = c.string(.taxOffice)
        email = c.object(.email)
        phone = c.object(.phone)
        address = c.object(.address)
    }
}

public struct OrderItem: Codable, Sendable, Equatable {
    public var id: String?
    public var salesChannelItemId: String?
    public var salesChannelProductId: String?
    public var salesChannelProductVariantId: String?
    public var externalId: String?
    public var name: String?
    public var quantity: Int?
    public var category: String?
    /// Unit price.
    public var price: Double?
    public var total: Double?
    /// Customs tariff number.
    public var hsCode: String?
    /// Country of origin code.
    public var origin: String?
    public var sku: String?
    public var image: String?
    public var weight: Double?
    public var dimensions: Dimensions?
    public var status: String?
    public var discount: Double?
    public var tax: Double?
    public var taxRate: Double?

    public init(id: String? = nil, salesChannelItemId: String? = nil, salesChannelProductId: String? = nil,
        salesChannelProductVariantId: String? = nil, externalId: String? = nil, name: String? = nil,
        quantity: Int? = nil, category: String? = nil, price: Double? = nil, total: Double? = nil,
        hsCode: String? = nil, origin: String? = nil, sku: String? = nil, image: String? = nil, weight: Double? = nil,
        dimensions: Dimensions? = nil, status: String? = nil, discount: Double? = nil, tax: Double? = nil,
        taxRate: Double? = nil) {
        self.id = id
        self.salesChannelItemId = salesChannelItemId
        self.salesChannelProductId = salesChannelProductId
        self.salesChannelProductVariantId = salesChannelProductVariantId
        self.externalId = externalId
        self.name = name
        self.quantity = quantity
        self.category = category
        self.price = price
        self.total = total
        self.hsCode = hsCode
        self.origin = origin
        self.sku = sku
        self.image = image
        self.weight = weight
        self.dimensions = dimensions
        self.status = status
        self.discount = discount
        self.tax = tax
        self.taxRate = taxRate
    }

    enum CodingKeys: String, CodingKey {
        case id
        case salesChannelItemId = "sales_channel_item_id"
        case salesChannelProductId = "sales_channel_product_id"
        case salesChannelProductVariantId = "sales_channel_product_variant_id"
        case externalId = "external_id"
        case name
        case quantity
        case category
        case price
        case total
        case hsCode = "hs_code"
        case origin
        case sku
        case image
        case weight
        case dimensions
        case status
        case discount
        case tax
        case taxRate = "tax_rate"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.string(.id)
        salesChannelItemId = c.string(.salesChannelItemId)
        salesChannelProductId = c.string(.salesChannelProductId)
        salesChannelProductVariantId = c.string(.salesChannelProductVariantId)
        externalId = c.string(.externalId)
        name = c.string(.name)
        quantity = c.int(.quantity)
        category = c.string(.category)
        price = c.double(.price)
        total = c.double(.total)
        hsCode = c.string(.hsCode)
        origin = c.string(.origin)
        sku = c.string(.sku)
        image = c.string(.image)
        weight = c.double(.weight)
        dimensions = c.object(.dimensions)
        status = c.string(.status)
        discount = c.double(.discount)
        tax = c.double(.tax)
        taxRate = c.double(.taxRate)
    }
}

public struct OrderPayment: Codable, Sendable, Equatable {
    /// See ``PaymentMethod``.
    public var method: String?
    /// Pending, completed, unknown.
    public var status: String?
    /// Cash on delivery only: cash or credit-card.
    public var type: String?

    public init(method: String? = nil, status: String? = nil, type: String? = nil) {
        self.method = method
        self.status = status
        self.type = type
    }

    enum CodingKeys: String, CodingKey {
        case method
        case status
        case type
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        method = c.string(.method)
        status = c.string(.status)
        type = c.string(.type)
    }
}

public struct OrderBilling: Codable, Sendable, Equatable {
    public var id: String?
    public var name: String?
    public var surname: String?
    public var company: String?
    public var email: String?
    public var phone: String?
    public var taxId: String?
    public var subTotal: Double?
    /// Shipping fee, excluding VAT.
    public var shipping: Double?
    /// VAT % for shipping; 20 when omitted.
    public var shippingTaxRate: Int?
    public var tax: Double?
    public var discount: Double?
    public var total: Double?
    public var currency: String?
    public var externalId: String?
    public var address: Address?
    public var invoiceStatus: String?

    public init(id: String? = nil, name: String? = nil, surname: String? = nil, company: String? = nil,
        email: String? = nil, phone: String? = nil, taxId: String? = nil, subTotal: Double? = nil,
        shipping: Double? = nil, shippingTaxRate: Int? = nil, tax: Double? = nil, discount: Double? = nil,
        total: Double? = nil, currency: String? = nil, externalId: String? = nil, address: Address? = nil,
        invoiceStatus: String? = nil) {
        self.id = id
        self.name = name
        self.surname = surname
        self.company = company
        self.email = email
        self.phone = phone
        self.taxId = taxId
        self.subTotal = subTotal
        self.shipping = shipping
        self.shippingTaxRate = shippingTaxRate
        self.tax = tax
        self.discount = discount
        self.total = total
        self.currency = currency
        self.externalId = externalId
        self.address = address
        self.invoiceStatus = invoiceStatus
    }

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case surname
        case company
        case email
        case phone
        case taxId = "tax_id"
        case subTotal = "sub_total"
        case shipping
        case shippingTaxRate = "shipping_tax_rate"
        case tax
        case discount
        case total
        case currency
        case externalId = "external_id"
        case address
        case invoiceStatus = "invoice_status"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.string(.id)
        name = c.string(.name)
        surname = c.string(.surname)
        company = c.string(.company)
        email = c.string(.email)
        phone = c.string(.phone)
        taxId = c.string(.taxId)
        subTotal = c.double(.subTotal)
        shipping = c.double(.shipping)
        shippingTaxRate = c.int(.shippingTaxRate)
        tax = c.double(.tax)
        discount = c.double(.discount)
        total = c.double(.total)
        currency = c.string(.currency)
        externalId = c.string(.externalId)
        address = c.object(.address)
        invoiceStatus = c.string(.invoiceStatus)
    }
}

/// The body of POST /orders. Customer, items, currency and price are required.
public struct OrderCreateRequest: Codable, Sendable, Equatable {
    public var salesChannel: SalesChannel?
    public var customer: Customer?
    public var items: [OrderItem]?
    public var note: String?
    public var language: String?
    /// E.g. TRY.
    public var currency: String?
    public var price: Double?
    public var payment: OrderPayment?
    public var billing: OrderBilling?
    public var placedAt: Date?

    public init(salesChannel: SalesChannel? = nil, customer: Customer? = nil, items: [OrderItem]? = nil,
        note: String? = nil, language: String? = nil, currency: String? = nil, price: Double? = nil,
        payment: OrderPayment? = nil, billing: OrderBilling? = nil, placedAt: Date? = nil) {
        self.salesChannel = salesChannel
        self.customer = customer
        self.items = items
        self.note = note
        self.language = language
        self.currency = currency
        self.price = price
        self.payment = payment
        self.billing = billing
        self.placedAt = placedAt
    }

    enum CodingKeys: String, CodingKey {
        case salesChannel = "sales_channel"
        case customer
        case items
        case note
        case language
        case currency
        case price
        case payment
        case billing
        case placedAt = "placed_at"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        salesChannel = c.object(.salesChannel)
        customer = c.object(.customer)
        items = c.list(.items)
        note = c.string(.note)
        language = c.string(.language)
        currency = c.string(.currency)
        price = c.double(.price)
        payment = c.object(.payment)
        billing = c.object(.billing)
        placedAt = c.date(.placedAt)
    }
}

/// The body of PUT /orders/{id}. Fields left null are not sent.
public struct OrderUpdateRequest: Codable, Sendable, Equatable {
    public var customer: Customer?
    public var items: [OrderItem]?
    public var note: String?
    public var currency: String?
    public var price: Double?

    public init(customer: Customer? = nil, items: [OrderItem]? = nil, note: String? = nil, currency: String? = nil,
        price: Double? = nil) {
        self.customer = customer
        self.items = items
        self.note = note
        self.currency = currency
        self.price = price
    }

    enum CodingKeys: String, CodingKey {
        case customer
        case items
        case note
        case currency
        case price
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        customer = c.object(.customer)
        items = c.list(.items)
        note = c.string(.note)
        currency = c.string(.currency)
        price = c.double(.price)
    }
}

public struct Order: Codable, Sendable, Equatable {
    public var id: String?
    public var userId: String?
    public var status: String?
    public var salesChannel: SalesChannel?
    public var customer: Customer?
    public var items: [OrderItem]?
    public var note: String?
    public var language: String?
    public var currency: String?
    public var price: Double?
    public var payment: OrderPayment?
    public var billing: OrderBilling?
    public var placedAt: Date?
    /// Raw JSON: the docs leave the shape open.
    public var shipments: [JSONValue]?
    /// Raw JSON: the docs leave the shape open.
    public var activities: [JSONValue]?
    public var createdAt: Date?
    public var updatedAt: Date?
    public var deletedAt: Date?

    public init(id: String? = nil, userId: String? = nil, status: String? = nil, salesChannel: SalesChannel? = nil,
        customer: Customer? = nil, items: [OrderItem]? = nil, note: String? = nil, language: String? = nil,
        currency: String? = nil, price: Double? = nil, payment: OrderPayment? = nil, billing: OrderBilling? = nil,
        placedAt: Date? = nil, shipments: [JSONValue]? = nil, activities: [JSONValue]? = nil, createdAt: Date? = nil,
        updatedAt: Date? = nil, deletedAt: Date? = nil) {
        self.id = id
        self.userId = userId
        self.status = status
        self.salesChannel = salesChannel
        self.customer = customer
        self.items = items
        self.note = note
        self.language = language
        self.currency = currency
        self.price = price
        self.payment = payment
        self.billing = billing
        self.placedAt = placedAt
        self.shipments = shipments
        self.activities = activities
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.deletedAt = deletedAt
    }

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case status
        case salesChannel = "sales_channel"
        case customer
        case items
        case note
        case language
        case currency
        case price
        case payment
        case billing
        case placedAt = "placed_at"
        case shipments
        case activities
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case deletedAt = "deleted_at"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.string(.id)
        userId = c.string(.userId)
        status = c.string(.status)
        salesChannel = c.object(.salesChannel)
        customer = c.object(.customer)
        items = c.list(.items)
        note = c.string(.note)
        language = c.string(.language)
        currency = c.string(.currency)
        price = c.double(.price)
        payment = c.object(.payment)
        billing = c.object(.billing)
        placedAt = c.date(.placedAt)
        shipments = c.list(.shipments)
        activities = c.list(.activities)
        createdAt = c.date(.createdAt)
        updatedAt = c.date(.updatedAt)
        deletedAt = c.date(.deletedAt)
    }
}
