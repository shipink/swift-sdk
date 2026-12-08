import Foundation

public struct SalesInvoice: Codable, Sendable, Equatable {
    public var id: String?
    public var no: String?
    public var date: Date?
    public var url: String?

    public init(id: String? = nil, no: String? = nil, date: Date? = nil, url: String? = nil) {
        self.id = id
        self.no = no
        self.date = date
        self.url = url
    }

    enum CodingKeys: String, CodingKey {
        case id
        case no
        case date
        case url
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.string(.id)
        no = c.string(.no)
        date = c.date(.date)
        url = c.string(.url)
    }
}

/// The carrier-side identifiers and settings of a shipment.
public struct ShipmentCarrier: Codable, Sendable, Equatable {
    /// The carrier's own number.
    public var shipmentId: String?
    public var trackingUrl: String?
    public var invoiceId: String?
    public var waybillId: String?
    public var carrierId: String?
    public var carrierServiceId: String?
    public var carrierAccountId: String?
    public var shipmentType: String?
    public var language: String?
    public var settings: ShipmentCarrierSettings?

    public init(shipmentId: String? = nil, trackingUrl: String? = nil, invoiceId: String? = nil,
        waybillId: String? = nil, carrierId: String? = nil, carrierServiceId: String? = nil,
        carrierAccountId: String? = nil, shipmentType: String? = nil, language: String? = nil,
        settings: ShipmentCarrierSettings? = nil) {
        self.shipmentId = shipmentId
        self.trackingUrl = trackingUrl
        self.invoiceId = invoiceId
        self.waybillId = waybillId
        self.carrierId = carrierId
        self.carrierServiceId = carrierServiceId
        self.carrierAccountId = carrierAccountId
        self.shipmentType = shipmentType
        self.language = language
        self.settings = settings
    }

    enum CodingKeys: String, CodingKey {
        case shipmentId = "shipment_id"
        case trackingUrl = "tracking_url"
        case invoiceId = "invoice_id"
        case waybillId = "waybill_id"
        case carrierId = "carrier_id"
        case carrierServiceId = "carrier_service_id"
        case carrierAccountId = "carrier_account_id"
        case shipmentType = "shipment_type"
        case language
        case settings
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        shipmentId = c.string(.shipmentId)
        trackingUrl = c.string(.trackingUrl)
        invoiceId = c.string(.invoiceId)
        waybillId = c.string(.waybillId)
        carrierId = c.string(.carrierId)
        carrierServiceId = c.string(.carrierServiceId)
        carrierAccountId = c.string(.carrierAccountId)
        shipmentType = c.string(.shipmentType)
        language = c.string(.language)
        settings = c.object(.settings)
    }
}

public struct ShipmentCarrierSettings: Codable, Sendable, Equatable {
    public var systemAccount: Bool?
    public var denominator: Double?
    public var isMarketplace: Bool?
    public var labelIdRange: String?
    public var labelSupport: Bool?
    public var returnSupport: Bool?
    public var paymentType: PaymentTypeSupport?

    public init(systemAccount: Bool? = nil, denominator: Double? = nil, isMarketplace: Bool? = nil,
        labelIdRange: String? = nil, labelSupport: Bool? = nil, returnSupport: Bool? = nil,
        paymentType: PaymentTypeSupport? = nil) {
        self.systemAccount = systemAccount
        self.denominator = denominator
        self.isMarketplace = isMarketplace
        self.labelIdRange = labelIdRange
        self.labelSupport = labelSupport
        self.returnSupport = returnSupport
        self.paymentType = paymentType
    }

    enum CodingKeys: String, CodingKey {
        case systemAccount = "system_account"
        case denominator
        case isMarketplace = "is_marketplace"
        case labelIdRange = "label_id_range"
        case labelSupport = "label_support"
        case returnSupport = "return_support"
        case paymentType = "payment_type"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        systemAccount = c.bool(.systemAccount)
        denominator = c.double(.denominator)
        isMarketplace = c.bool(.isMarketplace)
        labelIdRange = c.string(.labelIdRange)
        labelSupport = c.bool(.labelSupport)
        returnSupport = c.bool(.returnSupport)
        paymentType = c.object(.paymentType)
    }
}

/// The sender or the recipient of a shipment.
public struct ShipmentParty: Codable, Sendable, Equatable {
    public var id: String?
    public var name: String?
    public var taxId: String?
    public var taxOffice: String?
    public var company: String?
    public var email: Email?
    public var phone: Phone?
    public var address: Address?
    public var returnAddress: Address?

    public init(id: String? = nil, name: String? = nil, taxId: String? = nil, taxOffice: String? = nil,
        company: String? = nil, email: Email? = nil, phone: Phone? = nil, address: Address? = nil,
        returnAddress: Address? = nil) {
        self.id = id
        self.name = name
        self.taxId = taxId
        self.taxOffice = taxOffice
        self.company = company
        self.email = email
        self.phone = phone
        self.address = address
        self.returnAddress = returnAddress
    }

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case taxId = "tax_id"
        case taxOffice = "tax_office"
        case company
        case email
        case phone
        case address
        case returnAddress = "return_address"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.string(.id)
        name = c.string(.name)
        taxId = c.string(.taxId)
        taxOffice = c.string(.taxOffice)
        company = c.string(.company)
        email = c.object(.email)
        phone = c.object(.phone)
        address = c.object(.address)
        returnAddress = c.object(.returnAddress)
    }
}

public struct ShipmentItem: Codable, Sendable, Equatable {
    public var id: String?
    public var name: String?
    public var category: String?
    public var quantity: Int?
    public var unitPrice: Double?
    public var origin: String?
    public var hsCode: String?
    public var sku: String?
    public var weight: Double?
    public var dimensions: Dimensions?

    public init(id: String? = nil, name: String? = nil, category: String? = nil, quantity: Int? = nil,
        unitPrice: Double? = nil, origin: String? = nil, hsCode: String? = nil, sku: String? = nil,
        weight: Double? = nil, dimensions: Dimensions? = nil) {
        self.id = id
        self.name = name
        self.category = category
        self.quantity = quantity
        self.unitPrice = unitPrice
        self.origin = origin
        self.hsCode = hsCode
        self.sku = sku
        self.weight = weight
        self.dimensions = dimensions
    }

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case category
        case quantity
        case unitPrice = "unit_price"
        case origin
        case hsCode = "hs_code"
        case sku
        case weight
        case dimensions
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.string(.id)
        name = c.string(.name)
        category = c.string(.category)
        quantity = c.int(.quantity)
        unitPrice = c.double(.unitPrice)
        origin = c.string(.origin)
        hsCode = c.string(.hsCode)
        sku = c.string(.sku)
        weight = c.double(.weight)
        dimensions = c.object(.dimensions)
    }
}

public struct ShipmentTracking: Codable, Sendable, Equatable {
    /// Pass to trackings.get.
    public var id: String?
    public var url: String?
    public var estimatedDeliveryAt: Date?
    public var updatedAt: Date?
    /// See ``TrackingStatusCode``.
    public var status: String?

    public init(id: String? = nil, url: String? = nil, estimatedDeliveryAt: Date? = nil, updatedAt: Date? = nil,
        status: String? = nil) {
        self.id = id
        self.url = url
        self.estimatedDeliveryAt = estimatedDeliveryAt
        self.updatedAt = updatedAt
        self.status = status
    }

    enum CodingKeys: String, CodingKey {
        case id
        case url
        case estimatedDeliveryAt = "estimated_delivery_at"
        case updatedAt = "updated_at"
        case status
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.string(.id)
        url = c.string(.url)
        estimatedDeliveryAt = c.date(.estimatedDeliveryAt)
        updatedAt = c.date(.updatedAt)
        status = c.string(.status)
    }
}

public struct ShipmentRate: Codable, Sendable, Equatable {
    /// Excluding VAT.
    public var estimatedPrice: Double?
    public var estimatedWeight: Double?
    public var estimatedAt: Date?
    /// What the carrier reported, excluding VAT.
    public var actualPrice: Double?
    public var actualWeight: Double?
    /// Surcharge, excluding VAT; Shipink agreements only.
    public var heavyLoadFee: Double?

    public init(estimatedPrice: Double? = nil, estimatedWeight: Double? = nil, estimatedAt: Date? = nil,
        actualPrice: Double? = nil, actualWeight: Double? = nil, heavyLoadFee: Double? = nil) {
        self.estimatedPrice = estimatedPrice
        self.estimatedWeight = estimatedWeight
        self.estimatedAt = estimatedAt
        self.actualPrice = actualPrice
        self.actualWeight = actualWeight
        self.heavyLoadFee = heavyLoadFee
    }

    enum CodingKeys: String, CodingKey {
        case estimatedPrice = "estimated_price"
        case estimatedWeight = "estimated_weight"
        case estimatedAt = "estimated_at"
        case actualPrice = "actual_price"
        case actualWeight = "actual_weight"
        case heavyLoadFee = "heavy_load_fee"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        estimatedPrice = c.double(.estimatedPrice)
        estimatedWeight = c.double(.estimatedWeight)
        estimatedAt = c.date(.estimatedAt)
        actualPrice = c.double(.actualPrice)
        actualWeight = c.double(.actualWeight)
        heavyLoadFee = c.double(.heavyLoadFee)
    }
}

public struct ShipmentExtras: Codable, Sendable, Equatable {
    public var signatureConfirmation: String?
    public var justDocument: Bool?
    public var addressValidation: Bool?
    public var nightDelivery: Bool?
    public var saturdayDelivery: Bool?
    public var hasAlcohol: Bool?
    public var carbonNeutral: Bool?

    public init(signatureConfirmation: String? = nil, justDocument: Bool? = nil, addressValidation: Bool? = nil,
        nightDelivery: Bool? = nil, saturdayDelivery: Bool? = nil, hasAlcohol: Bool? = nil, carbonNeutral: Bool? = nil) {
        self.signatureConfirmation = signatureConfirmation
        self.justDocument = justDocument
        self.addressValidation = addressValidation
        self.nightDelivery = nightDelivery
        self.saturdayDelivery = saturdayDelivery
        self.hasAlcohol = hasAlcohol
        self.carbonNeutral = carbonNeutral
    }

    enum CodingKeys: String, CodingKey {
        case signatureConfirmation = "signature_confirmation"
        case justDocument = "just_document"
        case addressValidation = "address_validation"
        case nightDelivery = "night_delivery"
        case saturdayDelivery = "saturday_delivery"
        case hasAlcohol = "has_alcohol"
        case carbonNeutral = "carbon_neutral"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        signatureConfirmation = c.string(.signatureConfirmation)
        justDocument = c.bool(.justDocument)
        addressValidation = c.bool(.addressValidation)
        nightDelivery = c.bool(.nightDelivery)
        saturdayDelivery = c.bool(.saturdayDelivery)
        hasAlcohol = c.bool(.hasAlcohol)
        carbonNeutral = c.bool(.carbonNeutral)
    }
}

public struct ShipmentLabel: Codable, Sendable, Equatable {
    public var id: String?
    /// "ready" once it can be downloaded.
    public var process: String?
    public var readyAt: Date?
    /// Returns 404 until the label is ready.
    public var pdf: String?
    public var png: String?
    public var zpl: String?

    public init(id: String? = nil, process: String? = nil, readyAt: Date? = nil, pdf: String? = nil,
        png: String? = nil, zpl: String? = nil) {
        self.id = id
        self.process = process
        self.readyAt = readyAt
        self.pdf = pdf
        self.png = png
        self.zpl = zpl
    }

    /// Whether the label can be downloaded.
    public var isReady: Bool { process == "ready" }

    enum CodingKeys: String, CodingKey {
        case id
        case process
        case readyAt = "ready_at"
        case pdf
        case png
        case zpl
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.string(.id)
        process = c.string(.process)
        readyAt = c.date(.readyAt)
        pdf = c.string(.pdf)
        png = c.string(.png)
        zpl = c.string(.zpl)
    }
}

public struct DocumentLink: Codable, Sendable, Equatable {
    public var url: String?

    public init(url: String? = nil) {
        self.url = url
    }

    enum CodingKeys: String, CodingKey {
        case url
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        url = c.string(.url)
    }
}

public struct ShipmentDocument: Codable, Sendable, Equatable {
    public var labels: [ShipmentLabel]?
    public var customsDeclaration: DocumentLink?
    public var salesInvoice: SalesInvoice?
    public var proforma: JSONValue?
    /// Exports from Turkey only.
    public var etgbForm: DocumentLink?

    public init(labels: [ShipmentLabel]? = nil, customsDeclaration: DocumentLink? = nil,
        salesInvoice: SalesInvoice? = nil, proforma: JSONValue? = nil, etgbForm: DocumentLink? = nil) {
        self.labels = labels
        self.customsDeclaration = customsDeclaration
        self.salesInvoice = salesInvoice
        self.proforma = proforma
        self.etgbForm = etgbForm
    }

    enum CodingKeys: String, CodingKey {
        case labels
        case customsDeclaration = "customs_declaration"
        case salesInvoice = "sales_invoice"
        case proforma
        case etgbForm = "etgb_form"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        labels = c.list(.labels)
        customsDeclaration = c.object(.customsDeclaration)
        salesInvoice = c.object(.salesInvoice)
        proforma = c.json(.proforma)
        etgbForm = c.object(.etgbForm)
    }
}

/// Who pays, or what is collected on delivery. Set it on a shipment to make it cash on delivery.
public struct ShipmentPayment: Codable, Sendable, Equatable {
    /// Defaults to the order currency.
    public var currency: String?
    /// Amount to collect from the recipient.
    public var amount: Double?
    /// See ``PaymentType``.
    public var type: String?

    public init(currency: String? = nil, amount: Double? = nil, type: String? = nil) {
        self.currency = currency
        self.amount = amount
        self.type = type
    }

    enum CodingKeys: String, CodingKey {
        case currency
        case amount
        case type
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        currency = c.string(.currency)
        amount = c.double(.amount)
        type = c.string(.type)
    }
}

/// The body of POST /shipments. Order id, carrier service id, carrier account id, warehouse id and packages are required.
public struct ShipmentCreateRequest: Codable, Sendable, Equatable {
    public var orderId: String?
    /// Carrier service id of the chosen rate.
    public var carrierServiceId: String?
    /// Carrier account id of the chosen rate.
    public var carrierAccountId: String?
    public var warehouseId: String?
    /// Outgoing when null; see ``Direction``.
    public var direction: String?
    /// Required on Shipink agreements.
    public var cardId: String?
    public var packages: [Package]?
    /// Set for cash on delivery.
    public var payment: ShipmentPayment?
    /// International shipments only; see ``Incoterm``.
    public var incoterm: String?
    public var salesInvoice: SalesInvoice?
    public var createInvoice: Bool?
    public var extras: ShipmentExtras?

    public init(orderId: String? = nil, carrierServiceId: String? = nil, carrierAccountId: String? = nil,
        warehouseId: String? = nil, direction: String? = nil, cardId: String? = nil, packages: [Package]? = nil,
        payment: ShipmentPayment? = nil, incoterm: String? = nil, salesInvoice: SalesInvoice? = nil,
        createInvoice: Bool? = nil, extras: ShipmentExtras? = nil) {
        self.orderId = orderId
        self.carrierServiceId = carrierServiceId
        self.carrierAccountId = carrierAccountId
        self.warehouseId = warehouseId
        self.direction = direction
        self.cardId = cardId
        self.packages = packages
        self.payment = payment
        self.incoterm = incoterm
        self.salesInvoice = salesInvoice
        self.createInvoice = createInvoice
        self.extras = extras
    }

    enum CodingKeys: String, CodingKey {
        case orderId = "order_id"
        case carrierServiceId = "carrier_service_id"
        case carrierAccountId = "carrier_account_id"
        case warehouseId = "warehouse_id"
        case direction
        case cardId = "card_id"
        case packages
        case payment
        case incoterm
        case salesInvoice = "sales_invoice"
        case createInvoice = "create_invoice"
        case extras
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        orderId = c.string(.orderId)
        carrierServiceId = c.string(.carrierServiceId)
        carrierAccountId = c.string(.carrierAccountId)
        warehouseId = c.string(.warehouseId)
        direction = c.string(.direction)
        cardId = c.string(.cardId)
        packages = c.list(.packages)
        payment = c.object(.payment)
        incoterm = c.string(.incoterm)
        salesInvoice = c.object(.salesInvoice)
        createInvoice = c.bool(.createInvoice)
        extras = c.object(.extras)
    }
}

public struct Shipment: Codable, Sendable, Equatable {
    public var id: String?
    public var userId: String?
    public var orderId: String?
    public var carrier: ShipmentCarrier?
    public var content: String?
    public var language: String?
    public var note: String?
    public var packages: [Package]?
    public var sender: ShipmentParty?
    public var recipient: ShipmentParty?
    public var items: [ShipmentItem]?
    public var payment: ShipmentPayment?
    public var customs: ShipmentCustoms?
    public var extras: ShipmentExtras?
    public var document: ShipmentDocument?
    public var tracking: ShipmentTracking?
    public var rate: ShipmentRate?
    public var direction: String?
    public var source: String?
    public var isAsync: Bool?
    public var createInvoice: Bool?
    public var shippedAt: Date?
    public var deliveredAt: Date?
    public var createdAt: Date?
    public var updatedAt: Date?
    public var deletedAt: Date?

    public init(id: String? = nil, userId: String? = nil, orderId: String? = nil, carrier: ShipmentCarrier? = nil,
        content: String? = nil, language: String? = nil, note: String? = nil, packages: [Package]? = nil,
        sender: ShipmentParty? = nil, recipient: ShipmentParty? = nil, items: [ShipmentItem]? = nil,
        payment: ShipmentPayment? = nil, customs: ShipmentCustoms? = nil, extras: ShipmentExtras? = nil,
        document: ShipmentDocument? = nil, tracking: ShipmentTracking? = nil, rate: ShipmentRate? = nil,
        direction: String? = nil, source: String? = nil, isAsync: Bool? = nil, createInvoice: Bool? = nil,
        shippedAt: Date? = nil, deliveredAt: Date? = nil, createdAt: Date? = nil, updatedAt: Date? = nil,
        deletedAt: Date? = nil) {
        self.id = id
        self.userId = userId
        self.orderId = orderId
        self.carrier = carrier
        self.content = content
        self.language = language
        self.note = note
        self.packages = packages
        self.sender = sender
        self.recipient = recipient
        self.items = items
        self.payment = payment
        self.customs = customs
        self.extras = extras
        self.document = document
        self.tracking = tracking
        self.rate = rate
        self.direction = direction
        self.source = source
        self.isAsync = isAsync
        self.createInvoice = createInvoice
        self.shippedAt = shippedAt
        self.deliveredAt = deliveredAt
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.deletedAt = deletedAt
    }

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case orderId = "order_id"
        case carrier
        case content
        case language
        case note
        case packages
        case sender
        case recipient
        case items
        case payment
        case customs
        case extras
        case document
        case tracking
        case rate
        case direction
        case source
        case isAsync = "async"
        case createInvoice = "create_invoice"
        case shippedAt = "shipped_at"
        case deliveredAt = "delivered_at"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case deletedAt = "deleted_at"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.string(.id)
        userId = c.string(.userId)
        orderId = c.string(.orderId)
        carrier = c.object(.carrier)
        content = c.string(.content)
        language = c.string(.language)
        note = c.string(.note)
        packages = c.list(.packages)
        sender = c.object(.sender)
        recipient = c.object(.recipient)
        items = c.list(.items)
        payment = c.object(.payment)
        customs = c.object(.customs)
        extras = c.object(.extras)
        document = c.object(.document)
        tracking = c.object(.tracking)
        rate = c.object(.rate)
        direction = c.string(.direction)
        source = c.string(.source)
        isAsync = c.bool(.isAsync)
        createInvoice = c.bool(.createInvoice)
        shippedAt = c.date(.shippedAt)
        deliveredAt = c.date(.deliveredAt)
        createdAt = c.date(.createdAt)
        updatedAt = c.date(.updatedAt)
        deletedAt = c.date(.deletedAt)
    }
}
