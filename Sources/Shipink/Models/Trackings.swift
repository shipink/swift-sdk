import Foundation

public struct Tracking: Codable, Sendable, Equatable {
    public var id: String?
    public var shipmentId: String?
    public var orderId: String?
    public var direction: String?
    public var carrier: TrackingCarrier?
    /// Current status.
    public var status: TrackingStatus?
    /// Every status so far.
    public var history: [TrackingStatus]?
    public var deliveryPlannedDate: String?
    public var createdAt: Date?
    public var updatedAt: Date?

    public init(id: String? = nil, shipmentId: String? = nil, orderId: String? = nil, direction: String? = nil,
        carrier: TrackingCarrier? = nil, status: TrackingStatus? = nil, history: [TrackingStatus]? = nil,
        deliveryPlannedDate: String? = nil, createdAt: Date? = nil, updatedAt: Date? = nil) {
        self.id = id
        self.shipmentId = shipmentId
        self.orderId = orderId
        self.direction = direction
        self.carrier = carrier
        self.status = status
        self.history = history
        self.deliveryPlannedDate = deliveryPlannedDate
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    enum CodingKeys: String, CodingKey {
        case id
        case shipmentId = "shipment_id"
        case orderId = "order_id"
        case direction
        case carrier
        case status
        case history
        case deliveryPlannedDate = "delivery_planned_date"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.string(.id)
        shipmentId = c.string(.shipmentId)
        orderId = c.string(.orderId)
        direction = c.string(.direction)
        carrier = c.object(.carrier)
        status = c.object(.status)
        history = c.list(.history)
        deliveryPlannedDate = c.string(.deliveryPlannedDate)
        createdAt = c.date(.createdAt)
        updatedAt = c.date(.updatedAt)
    }
}

public struct TrackingCarrier: Codable, Sendable, Equatable {
    public var shipmentId: String?
    public var trackingUrl: String?

    public init(shipmentId: String? = nil, trackingUrl: String? = nil) {
        self.shipmentId = shipmentId
        self.trackingUrl = trackingUrl
    }

    enum CodingKeys: String, CodingKey {
        case shipmentId = "shipment_id"
        case trackingUrl = "tracking_url"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        shipmentId = c.string(.shipmentId)
        trackingUrl = c.string(.trackingUrl)
    }
}

public struct TrackingStatus: Codable, Sendable, Equatable {
    /// See ``TrackingStatusCode``.
    public var code: String?
    public var detail: String?
    public var message: String?
    public var location: String?
    public var date: Date?
    /// Raw status reported by the carrier.
    public var carrier: CarrierStatus?

    public init(code: String? = nil, detail: String? = nil, message: String? = nil, location: String? = nil,
        date: Date? = nil, carrier: CarrierStatus? = nil) {
        self.code = code
        self.detail = detail
        self.message = message
        self.location = location
        self.date = date
        self.carrier = carrier
    }

    enum CodingKeys: String, CodingKey {
        case code
        case detail
        case message
        case location
        case date
        case carrier
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        code = c.string(.code)
        detail = c.string(.detail)
        message = c.string(.message)
        location = c.string(.location)
        date = c.date(.date)
        carrier = c.object(.carrier)
    }
}

public struct CarrierStatus: Codable, Sendable, Equatable {
    public var code: String?
    public var detail: String?
    public var message: String?

    public init(code: String? = nil, detail: String? = nil, message: String? = nil) {
        self.code = code
        self.detail = detail
        self.message = message
    }

    enum CodingKeys: String, CodingKey {
        case code
        case detail
        case message
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        code = c.string(.code)
        detail = c.string(.detail)
        message = c.string(.message)
    }
}
