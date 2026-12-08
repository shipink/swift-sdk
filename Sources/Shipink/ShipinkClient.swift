import Foundation

#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// The Shipink API.
///
/// Make one and keep it: it logs in at the first call, keeps the token and renews it on its own.
/// It is safe to use from many tasks at once.
///
///     let shipink = ShipinkClient(username: "you@example.com", password: "...")
///     let orders = try await shipink.orders.list()
public final class ShipinkClient: Sendable {
    public enum Environment: Sendable {
        /// `https://api.shipink.io`
        case production
        /// `https://api.dev.shipink.io`: test data, no real labels.
        case test

        public var baseURL: URL {
            switch self {
            case .production: return URL(string: "https://api.shipink.io")!
            case .test: return URL(string: "https://api.dev.shipink.io")!
            }
        }
    }

    public let orders: OrdersResource
    public let shipments: ShipmentsResource
    public let rates: RatesResource
    public let trackings: TrackingsResource
    public let addresses: AddressesResource
    public let warehouses: WarehousesResource
    public let carriers: CarriersResource
    public let carrierServices: CarrierServicesResource
    public let carrierAccounts: CarrierAccountsResource
    public let cards: CardsResource

    /// - Parameters:
    ///   - baseURL: Replaces the environment's address.
    ///   - timeout: Seconds one call may take.
    ///   - shipmentTimeout: Seconds `shipments.create` may take; it waits for the carrier.
    ///   - maxRetries: How often a call that is safe to repeat is sent again.
    ///   - session: The `URLSession` the calls go through.
    ///   - tokenStore: Keeps the token between launches.
    public convenience init(
        username: String, password: String, environment: Environment = .production, baseURL: URL? = nil,
        timeout: TimeInterval = 30, shipmentTimeout: TimeInterval = 60, maxRetries: Int = 2,
        session: URLSession = .shared, tokenStore: (any TokenStore)? = nil
    ) {
        self.init(
            transport: Transport(
                baseURL: (baseURL ?? environment.baseURL).absoluteString, username: username, password: password,
                timeout: timeout, shipmentTimeout: shipmentTimeout, maxRetries: maxRetries,
                sender: URLSessionSender(session: session), store: tokenStore))
    }

    init(transport: Transport) {
        orders = OrdersResource(transport: transport)
        shipments = ShipmentsResource(transport: transport)
        rates = RatesResource(transport: transport)
        trackings = TrackingsResource(transport: transport)
        addresses = AddressesResource(transport: transport)
        warehouses = WarehousesResource(transport: transport)
        carriers = CarriersResource(transport: transport)
        carrierServices = CarrierServicesResource(transport: transport)
        carrierAccounts = CarrierAccountsResource(transport: transport)
        cards = CardsResource(transport: transport)
    }
}
