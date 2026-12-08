import Foundation

/// Orders: what the customer bought and where it goes.
public struct OrdersResource: Sendable {
    let transport: Transport

    /// One page of orders. `limit` is at most 100.
    public func list(page: Int = 1, limit: Int = 10) async throws -> Page<Order> {
        try await transport.page("/orders", page: page, limit: limit)
    }

    /// Every order, fetched page by page as the loop goes on.
    public func all() -> AsyncThrowingStream<Order, Error> {
        transport.all("/orders")
    }

    public func get(_ id: String) async throws -> Order {
        try await transport.one("GET", Transport.id("/orders", id))
    }

    public func create(_ order: OrderCreateRequest) async throws -> Order {
        try await transport.one("POST", "/orders", body: Transport.encode(order))
    }

    /// Changes the fields that are set in `changes`.
    public func update(_ id: String, _ changes: OrderUpdateRequest) async throws -> Order {
        try await transport.one("PUT", Transport.id("/orders", id), body: Transport.encode(changes))
    }

    public func delete(_ id: String) async throws {
        try await transport.delete(Transport.id("/orders", id))
    }
}

/// Shipments and their labels.
public struct ShipmentsResource: Sendable {
    let transport: Transport

    /// One page of shipments. `limit` is at most 100.
    public func list(page: Int = 1, limit: Int = 10) async throws -> Page<Shipment> {
        try await transport.page("/shipments", page: page, limit: limit)
    }

    /// Every shipment, fetched page by page as the loop goes on.
    public func all() -> AsyncThrowingStream<Shipment, Error> {
        transport.all("/shipments")
    }

    public func get(_ id: String) async throws -> Shipment {
        try await transport.one("GET", Transport.id("/shipments", id))
    }

    /// Buys the label. It waits for the carrier (up to 45 seconds) and is not idempotent: after
    /// `ShipinkError.timeout` or `ShipinkError.connection` the shipment may exist, so look for it
    /// in ``list(page:limit:)`` before you send it again.
    ///
    /// `labelLanguage` is the language of the label, `tr` or `en`.
    public func create(_ shipment: ShipmentCreateRequest, labelLanguage: String? = nil) async throws -> Shipment {
        try await transport.one(
            "POST", "/shipments", body: Transport.encode(shipment), timeout: transport.shipmentTimeout,
            language: labelLanguage)
    }

    /// Cancels the shipment.
    public func delete(_ id: String) async throws {
        try await transport.delete(Transport.id("/shipments", id))
    }
}

/// Prices.
public struct RatesResource: Sendable {
    let transport: Transport

    /// What each carrier service would charge. A price of 0 means "no price for this route";
    /// see ``Rate/hasPrice``.
    public func calculate(_ request: RateRequest) async throws -> [Rate] {
        try await transport.list("POST", "/rates", body: Transport.encode(request))
    }
}

/// Where a shipment is.
public struct TrackingsResource: Sendable {
    let transport: Transport

    /// `id` is `shipment.tracking.id`, not the shipment id.
    public func get(_ id: String) async throws -> Tracking {
        try await transport.one("GET", Transport.id("/trackings", id))
    }
}

/// The address book.
public struct AddressesResource: Sendable {
    let transport: Transport

    /// One page of addresses, optionally only those that match a name, phone or email.
    /// `limit` is at most 100.
    public func list(
        page: Int = 1, limit: Int = 10, name: String? = nil, phone: String? = nil, email: String? = nil
    ) async throws -> Page<AddressBookEntry> {
        try await transport.page(
            "/addresses", page: page, limit: limit, filter: [("name", name), ("phone", phone), ("email", email)])
    }

    /// Every address, fetched page by page as the loop goes on.
    public func all(
        name: String? = nil, phone: String? = nil, email: String? = nil
    ) -> AsyncThrowingStream<AddressBookEntry, Error> {
        transport.all("/addresses", filter: [("name", name), ("phone", phone), ("email", email)])
    }

    public func get(_ id: String) async throws -> AddressBookEntry {
        try await transport.one("GET", Transport.id("/addresses", id))
    }

    public func create(_ address: AddressBookRequest) async throws -> AddressBookEntry {
        try await transport.one("POST", "/addresses", body: Transport.encode(address))
    }

    /// Changes the fields that are set in `changes`.
    public func update(_ id: String, _ changes: AddressBookRequest) async throws -> AddressBookEntry {
        try await transport.one("PUT", Transport.id("/addresses", id), body: Transport.encode(changes))
    }

    public func delete(_ id: String) async throws {
        try await transport.delete(Transport.id("/addresses", id))
    }
}

/// The addresses you ship from.
public struct WarehousesResource: Sendable {
    let transport: Transport

    /// One page of warehouses. `limit` is at most 100.
    public func list(page: Int = 1, limit: Int = 10) async throws -> Page<Warehouse> {
        try await transport.page("/warehouses", page: page, limit: limit)
    }

    /// Every warehouse, fetched page by page as the loop goes on.
    public func all() -> AsyncThrowingStream<Warehouse, Error> {
        transport.all("/warehouses")
    }

    public func get(_ id: String) async throws -> Warehouse {
        try await transport.one("GET", Transport.id("/warehouses", id))
    }

    public func create(_ warehouse: WarehouseRequest) async throws -> Warehouse {
        try await transport.one("POST", "/warehouses", body: Transport.encode(warehouse))
    }

    /// Changes the fields that are set in `changes`.
    public func update(_ id: String, _ changes: WarehouseRequest) async throws -> Warehouse {
        try await transport.one("PUT", Transport.id("/warehouses", id), body: Transport.encode(changes))
    }

    public func delete(_ id: String) async throws {
        try await transport.delete(Transport.id("/warehouses", id))
    }
}

/// The carriers Shipink works with.
public struct CarriersResource: Sendable {
    let transport: Transport

    public func list() async throws -> [Carrier] {
        try await transport.list("GET", "/carriers")
    }
}

/// The services the carriers offer.
public struct CarrierServicesResource: Sendable {
    let transport: Transport

    /// The services of one carrier (e.g. `sendeo`), or of all carriers when `carrierId` is nil.
    public func list(carrierId: String? = nil) async throws -> [CarrierService] {
        var path = "/carrier-services"
        if let carrierId, !carrierId.isEmpty { path += "?carrier_id=" + Transport.escape(carrierId) }
        return try await transport.list("GET", path)
    }
}

/// Your carrier accounts: Shipink agreements and your own contracts.
public struct CarrierAccountsResource: Sendable {
    let transport: Transport

    /// One page of carrier accounts. `limit` is at most 100.
    public func list(page: Int = 1, limit: Int = 10) async throws -> Page<CarrierAccount> {
        try await transport.page("/carrier-accounts", page: page, limit: limit)
    }

    /// Every carrier account, fetched page by page as the loop goes on.
    public func all() -> AsyncThrowingStream<CarrierAccount, Error> {
        transport.all("/carrier-accounts")
    }
}

/// The saved cards that pay for labels on Shipink agreements.
public struct CardsResource: Sendable {
    let transport: Transport

    /// One page of cards. `limit` is at most 100.
    public func list(page: Int = 1, limit: Int = 10) async throws -> Page<Card> {
        try await transport.page("/cards", page: page, limit: limit)
    }

    /// Every card, fetched page by page as the loop goes on.
    public func all() -> AsyncThrowingStream<Card, Error> {
        transport.all("/cards")
    }
}
