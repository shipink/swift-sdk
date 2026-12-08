import Foundation
import XCTest

import Shipink

/// The README's examples, so they keep compiling. The quick start also runs against the fake API
/// in `ReadmeTests`.
func quickStart(_ shipink: ShipinkClient) async throws -> String {
    // 1. An order
    let order = try await shipink.orders.create(
        OrderCreateRequest(
            customer: Customer(
                name: "Ayşe Yılmaz",
                phone: Phone(main: "905551112233"),
                address: Address(street: "Atatürk Cad. No: 1", city: "İstanbul", state: "Kadıköy", countryCode: "TR")),
            items: [OrderItem(name: "T-shirt", quantity: 1, price: 250)],
            currency: "TRY",
            price: 250))

    // 2. What it costs to ship
    let rates = try await shipink.rates.calculate(
        RateRequest(
            packages: [.of(weightKg: 1, lengthCm: 20, widthCm: 15, heightCm: 10)],
            recipient: [RateRecipient(city: "İstanbul", countryCode: "TR", state: "Kadıköy")],
            warehouseId: "your-warehouse-id"))
    guard let rate = rates.first(where: { $0.hasPrice }) else { return "no price" }

    // 3. The label
    let shipment = try await shipink.shipments.create(
        ShipmentCreateRequest(
            orderId: order.id,
            carrierServiceId: rate.carrierService?.id,
            carrierAccountId: rate.carrierAccountId,
            warehouseId: "your-warehouse-id",
            packages: [.of(weightKg: 1, lengthCm: 20, widthCm: 15, heightCm: 10)]),
        labelLanguage: "tr")

    return shipment.document?.labels?.first?.pdf ?? "the label is not ready yet"
}

func lists(_ shipink: ShipinkClient) async throws {
    let page = try await shipink.orders.list(page: 1, limit: 50)
    print(page.items.count, page.total ?? 0, page.hasMore)

    for try await order in shipink.orders.all() {
        print(order.id ?? "")
    }
}

func errors(_ shipink: ShipinkClient, _ request: ShipmentCreateRequest) async {
    do {
        let shipment = try await shipink.shipments.create(request)
        print(shipment.id ?? "")
    } catch let error as ShipinkError {
        switch error {
        case .api(let api) where api.code == ErrorCode.invalidInput:
            for detail in api.details { print(detail.field, detail.error) }
            print(api.carrierError ?? "")
        case .api(let api):
            print(api.status, api.code ?? "", api.message)
        case .authentication:
            print("Wrong username or password.")
        case .timeout, .connection:
            break
        case .invalidArgument(let message):
            print(message)
        }
    } catch {
        print(error)
    }
}

final class ReadmeTests: XCTestCase {
    func testTheQuickStartRuns() async throws {
        let h = Harness { call, _ in
            switch call.path {
            case "/orders": return (200, wrapped(#"{"id":"o1"}"#))
            case "/rates":
                return (
                    200,
                    wrapped(
                        #"[{"carrier_account_id":"ca0","carrier_service":{"id":"cs0","price":0}},{"carrier_account_id":"ca1","carrier_service":{"id":"cs1","price":80}}]"#
                    )
                )
            default: return (200, wrapped(#"{"id":"s1","document":{"labels":[{"pdf":"https://label/s1.pdf"}]}}"#))
            }
        }
        let label = try await quickStart(h.client)
        XCTAssertEqual(label, "https://label/s1.pdf")
        XCTAssertEqual(h.api.calls[2].json?["carrier_service_id"], .string("cs1"))
        XCTAssertEqual(h.api.calls[2].json?["order_id"], .string("o1"))
        XCTAssertEqual(h.api.calls[2].headers["X-Language"], "tr")
    }
}
