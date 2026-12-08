import Foundation
import XCTest

@testable import Shipink

final class TokenTests: XCTestCase {
    func testLogsInAtTheFirstCallAndOnlyOnce() async throws {
        let h = Harness { _, _ in (200, wrapped("[]")) }
        XCTAssertEqual(h.api.tokenCalls.count, 0)

        _ = try await h.client.orders.list()
        _ = try await h.client.orders.list()

        XCTAssertEqual(h.api.tokenCalls.count, 1)
        let login = h.api.tokenCalls[0]
        XCTAssertEqual(login.method, "POST")
        XCTAssertEqual(login.json?["username"]?.stringValue, "user@example.com")
        XCTAssertEqual(login.json?["password"]?.stringValue, "secret")
        XCTAssertNil(login.headers["Authorization"])
        XCTAssertEqual(h.api.calls.map { $0.headers["Authorization"] }, ["Bearer t1", "Bearer t1"])
        XCTAssertEqual(h.api.calls[0].headers["User-Agent"], "shipink-swift/0.1.0")
    }

    func testRenewsEarlyWithTheRefreshToken() async throws {
        let h = Harness { _, _ in (200, wrapped("[]")) }
        _ = try await h.client.orders.list()

        h.clock.advance(239)  // 300 s lifetime, renewed 60 s early
        _ = try await h.client.orders.list()
        XCTAssertEqual(h.api.tokenCalls.count, 1)

        h.clock.advance(2)
        _ = try await h.client.orders.list()
        XCTAssertEqual(h.api.tokenCalls.count, 2)
        XCTAssertEqual(h.api.tokenCalls[1].json, .object(["refresh_token": .string("r1")]))
        XCTAssertEqual(h.api.calls[2].headers["Authorization"], "Bearer t2")
    }

    func testAShortLifetimeIsRenewedAtHalfTime() async throws {
        let h = Harness { _, _ in (200, wrapped("[]")) }
        h.api.onToken { _, number in (200, #"{"access_token":"t\#(number)","expires_in":"40"}"#) }
        _ = try await h.client.orders.list()
        h.clock.advance(19)
        _ = try await h.client.orders.list()
        XCTAssertEqual(h.api.tokenCalls.count, 1)
        h.clock.advance(2)
        _ = try await h.client.orders.list()
        XCTAssertEqual(h.api.tokenCalls.count, 2)
        // No refresh token was given, so this is a login.
        XCTAssertNotNil(h.api.tokenCalls[1].json?["username"])
    }

    func testARejectedRefreshTokenLeadsToALoginAndIsNotOfferedAgain() async throws {
        let h = Harness { _, _ in (200, wrapped("[]")) }
        h.api.onToken { call, number in
            if call.json?["refresh_token"] != nil { return (400, #"{"error":"invalid_grant"}"#) }
            // Logins give no refresh token after the first.
            return number == 0
                ? (200, #"{"access_token":"a","refresh_token":"r","expires_in":300}"#)
                : (500, #"{"message":"down"}"#)
        }
        _ = try await h.client.orders.list()
        h.clock.advance(400)

        let error = await thrown { try await h.client.orders.list() }
        XCTAssertEqual(error?.apiError?.status, 500)
        XCTAssertEqual(h.api.tokenCalls.count, 3)  // login, refresh, login

        _ = await thrown { try await h.client.orders.list() }
        XCTAssertEqual(h.api.tokenCalls.count, 4)
        XCTAssertNotNil(h.api.tokenCalls[3].json?["username"], "the rejected refresh token was offered again")
    }

    func testAServerErrorAtTokenIsNotAnAuthenticationError() async throws {
        let h = Harness { _, _ in (200, wrapped("[]")) }
        h.api.onToken { _, number in
            number == 0
                ? (200, #"{"access_token":"a","refresh_token":"r","expires_in":300}"#)
                : (503, "<html>busy</html>")
        }
        _ = try await h.client.orders.list()
        h.clock.advance(400)

        let error = await thrown { try await h.client.orders.list() }
        guard case .api(let api) = error else { return XCTFail("\(String(describing: error))") }
        XCTAssertEqual(api.status, 503)
        XCTAssertEqual(api.body, "<html>busy</html>")
        // No login after the failed refresh, and the refresh token is still there for the next call.
        XCTAssertEqual(h.api.tokenCalls.count, 2)
        _ = await thrown { try await h.client.orders.list() }
        XCTAssertEqual(h.api.tokenCalls[2].json, .object(["refresh_token": .string("r")]))
    }

    func testAWrongPasswordIsAnAuthenticationError() async throws {
        let h = Harness()
        h.api.onToken { _, _ in
            (401, #"{"error":"invalid_grant","error_description":"Invalid user credentials"}"#)
        }
        let error = await thrown { try await h.client.carriers.list() }
        guard case .authentication(let api) = error else { return XCTFail("\(String(describing: error))") }
        XCTAssertEqual(api.status, 401)
        XCTAssertEqual(api.code, "invalid_grant")
        XCTAssertEqual(api.message, "Invalid user credentials")
        XCTAssertEqual(h.api.calls.count, 0)
    }

    func testATokenInsideTheWrapperIsRead() async throws {
        let h = Harness { _, _ in (200, wrapped("[]")) }
        h.api.onToken { _, _ in (200, wrapped(#"{"access_token":"inner","expires_in":300}"#)) }
        _ = try await h.client.orders.list()
        XCTAssertEqual(h.api.calls[0].headers["Authorization"], "Bearer inner")
    }

    func testA401GetsANewTokenAndOneMoreTry() async throws {
        let h = Harness { _, number in number == 0 ? (401, "") : (200, wrapped("[]")) }
        _ = try await h.client.orders.list()
        XCTAssertEqual(h.api.calls.map { $0.headers["Authorization"] }, ["Bearer t1", "Bearer t2"])
        XCTAssertEqual(h.sleeps.all, [])
    }

    func testASecond401IsGivenToTheCaller() async throws {
        let h = Harness { _, _ in (401, #"{"message":"Unauthorized"}"#) }
        let error = await thrown { try await h.client.orders.list() }
        XCTAssertEqual(error?.apiError?.status, 401)
        XCTAssertEqual(error?.message, "Unauthorized")
        XCTAssertEqual(h.api.calls.count, 2)
    }

    func testCallsAtTheSameTimeShareOneLogin() async throws {
        let h = Harness { _, _ in (200, wrapped("[]")) }
        h.api.onToken(delayNanoseconds: 50_000_000)
        try await withThrowingTaskGroup(of: Void.self) { group in
            for _ in 0..<8 {
                group.addTask { _ = try await h.client.orders.list() }
            }
            try await group.waitForAll()
        }
        XCTAssertEqual(h.api.tokenCalls.count, 1)
        XCTAssertEqual(h.api.calls.count, 8)
    }

    func testAStoredTokenIsUsedAndANewOneIsSaved() async throws {
        let store = MemoryStore()
        let first = Harness(store: store) { _, _ in (200, wrapped("[]")) }
        _ = try await first.client.orders.list()
        XCTAssertEqual(store.saved.count, 1)
        let (key, token) = try XCTUnwrap(store.saved.first)
        XCTAssertFalse(key.contains("user@example.com"))
        XCTAssertEqual(token.accessToken, "t1")
        XCTAssertEqual(token.refreshToken, "r1")
        XCTAssertEqual(token.expiresAt, first.clock.now.addingTimeInterval(240))

        // A new client, as after a restart of the app.
        let second = Harness(store: store) { _, _ in (200, wrapped("[]")) }
        _ = try await second.client.orders.list()
        XCTAssertEqual(second.api.tokenCalls.count, 0)
        XCTAssertEqual(second.api.calls[0].headers["Authorization"], "Bearer t1")

        // Another account does not get it.
        let other = Harness(username: "other@example.com", store: store) { _, _ in (200, wrapped("[]")) }
        _ = try await other.client.orders.list()
        XCTAssertEqual(other.api.tokenCalls.count, 1)
        XCTAssertEqual(store.saved.count, 2)
    }

    func testAStoreThatThrowsIsIgnored() async throws {
        let h = Harness(store: BrokenStore()) { _, _ in (200, wrapped("[]")) }
        _ = try await h.client.orders.list()
        XCTAssertEqual(h.api.tokenCalls.count, 1)
    }

    func testMissingCredentialsAreToldAtTheFirstCall() async throws {
        let h = Harness(password: "")
        let error = await thrown { try await h.client.orders.list() }
        XCTAssertEqual(error, .invalidArgument("Shipink: a password is required."))
        XCTAssertEqual(h.api.tokenCalls.count, 0)
    }
}

final class CallTests: XCTestCase {
    func testAListAnswerIsReadWithItsTotal() async throws {
        let h = Harness { _, _ in
            (200, wrapped(#"[{"id":"o1","price":"12.5","placed_at":"2026-03-04T05:06:07.123+03:00"},{"id":2}]"#, total: 25))
        }
        let page = try await h.client.orders.list(page: 2, limit: 10)

        XCTAssertEqual(h.api.calls[0].method, "GET")
        XCTAssertEqual(h.api.calls[0].path, "/orders?page=2&limit=10")
        XCTAssertEqual(page.items.map(\.id), ["o1", "2"])
        XCTAssertEqual(page.items[0].price, 12.5)
        XCTAssertEqual(page.items[0].placedAt?.timeIntervalSince1970 ?? 0, 1_772_589_967.123, accuracy: 0.0001)
        XCTAssertEqual(page.total, 25)
        XCTAssertTrue(page.hasMore)
        XCTAssertFalse(Page(items: [1], total: 20, page: 2, limit: 10).hasMore)
        XCTAssertTrue(Page(items: [1, 2], total: nil, page: 1, limit: 2).hasMore)
        XCTAssertFalse(Page(items: [1], total: nil, page: 1, limit: 2).hasMore)
    }

    func testAnAnswerWithoutTheWrapperIsRead() async throws {
        let h = Harness { call, _ in
            call.path == "/carriers" ? (200, #"[{"id":"sendeo"}]"#) : (200, #"{"id":"w1","name":"Depo"}"#)
        }
        let carriers = try await h.client.carriers.list()
        XCTAssertEqual(carriers.map(\.id), ["sendeo"])
        let warehouse = try await h.client.warehouses.get("w1")
        XCTAssertEqual(warehouse.name, "Depo")
    }

    func testOddFieldsDoNotFailTheAnswer() async throws {
        let h = Harness { _, _ in
            (
                200,
                wrapped(
                    #"{"id":"s1","async":"true","created_at":"0001-01-01T00:00:00Z","packages":[{"weight":"2"},"x",{"weight":3}],"sender":"none","customs":{"incoterm":"DAP","eori":"TR1"}}"#
                )
            )
        }
        let shipment = try await h.client.shipments.get("s1")
        XCTAssertEqual(shipment.isAsync, true)
        XCTAssertNil(shipment.createdAt)
        XCTAssertEqual(shipment.packages?.map(\.weight), [2, 3])
        XCTAssertNil(shipment.sender)
        XCTAssertEqual(shipment.customs, ShipmentCustoms(incoterm: Incoterm.dap, other: ["eori": .string("TR1")]))
    }

    func testAnErrorAnswerCarriesCodeMessageAndDetails() async throws {
        let h = Harness { _, _ in
            failure(
                422, code: "INVALID_INPUT", message: "Check the fields.",
                details: #"[{"field":"customer.name","error":"required"},{"field":"carrier_error","error":"Adres bulunamadı"}]"#)
        }
        let error = await thrown { try await h.client.orders.create(OrderCreateRequest()) }
        guard case .api(let api) = error else { return XCTFail("\(String(describing: error))") }
        XCTAssertEqual(api.status, 422)
        XCTAssertEqual(api.code, ErrorCode.invalidInput)
        XCTAssertEqual(error?.code, ErrorCode.invalidInput)
        XCTAssertEqual(api.message, "Check the fields.")
        XCTAssertEqual(api.details.first, ErrorDetail(field: "customer.name", error: "required"))
        XCTAssertEqual(api.carrierError, "Adres bulunamadı")
        XCTAssertFalse(api.isRetryable)
        XCTAssertEqual(h.api.calls.count, 1)
        XCTAssertEqual(
            error?.localizedDescription,
            "Shipink 422 INVALID_INPUT: Check the fields. [customer.name: required] [carrier_error: Adres bulunamadı]")
    }

    func testSuccessFalseWithA200IsAnError() async throws {
        let h = Harness { _, _ in failure(200, code: "NOT_FOUND") }
        let error = await thrown { try await h.client.orders.get("x") }
        XCTAssertEqual(error?.code, ErrorCode.notFound)
    }

    func testACarrierThatIsBusyIsTriedAgain() async throws {
        let h = Harness { _, number in
            number < 2 ? failure(503, code: "CARRIER_UNAVAILABLE") : (200, wrapped(#"{"id":"s1"}"#))
        }
        let shipment = try await h.client.shipments.create(ShipmentCreateRequest(orderId: "o1"))
        XCTAssertEqual(shipment.id, "s1")
        XCTAssertEqual(h.api.calls.count, 3)
        XCTAssertEqual(h.sleeps.all, [1, 2])
    }

    func testRetriesStopAtTheLimit() async throws {
        let h = Harness { _, _ in failure(504, code: "SHIPMENT_CARRIER_REQUEST_TIMEOUT") }
        let error = await thrown { try await h.client.shipments.create(ShipmentCreateRequest()) }
        XCTAssertEqual(error?.apiError?.isRetryable, true)
        XCTAssertEqual(h.api.calls.count, 3)
    }

    func testAGatewayErrorIsRetriedForReadsOnly() async throws {
        let reads = Harness { _, number in number == 0 ? (502, "<html>Bad Gateway</html>") : (200, wrapped("[]")) }
        _ = try await reads.client.carriers.list()
        XCTAssertEqual(reads.api.calls.count, 2)

        let writes = Harness { _, _ in (502, "<html>Bad Gateway</html>") }
        let error = await thrown { try await writes.client.orders.create(OrderCreateRequest()) }
        XCTAssertEqual(error?.apiError?.status, 502)
        XCTAssertEqual(error?.message, "Shipink request failed with HTTP 502.")
        XCTAssertEqual(writes.api.calls.count, 1)
    }

    func testANetworkFailureIsRetriedForReadsOnly() async throws {
        let reads = Harness { _, number in
            if number < 2 { throw ShipinkError.connection("reset") }
            return (200, wrapped("[]"))
        }
        _ = try await reads.client.carriers.list()
        XCTAssertEqual(reads.api.calls.count, 3)
        XCTAssertEqual(reads.sleeps.all, [1, 2])

        let writes = Harness { _, _ in throw ShipinkError.connection("reset") }
        let error = await thrown { try await writes.client.orders.delete("o1") }
        XCTAssertEqual(error, .connection("Shipink could not be reached (DELETE /orders/o1): reset"))
        XCTAssertEqual(writes.api.calls.count, 1)
    }

    func testATimeoutIsNeverRetried() async throws {
        let h = Harness { _, _ in throw ShipinkError.timeout("") }
        let error = await thrown { try await h.client.carriers.list() }
        XCTAssertEqual(error, .timeout("Shipink did not answer GET /carriers within 30 s."))
        XCTAssertEqual(h.api.calls.count, 1)
    }

    func testA200ThatIsNotJSONIsAnError() async throws {
        let h = Harness { _, _ in (200, "<html>Welcome to the proxy</html>") }
        let error = await thrown { try await h.client.orders.delete("o1") }
        XCTAssertEqual(error?.apiError?.status, 200)
        XCTAssertEqual(error?.apiError?.body, "<html>Welcome to the proxy</html>")
        XCTAssertEqual(error?.message, "Shipink answered /orders/o1 with something that is not JSON.")
    }

    func testDeleteAcceptsAnEmptyAnswer() async throws {
        for body in ["", "null", wrapped("null")] {
            let h = Harness { _, _ in (204, body) }
            try await h.client.shipments.delete("a b/ç")
            XCTAssertEqual(h.api.calls[0].method, "DELETE")
            XCTAssertEqual(h.api.calls[0].path, "/shipments/a%20b%2F%C3%A7")
        }
    }

    func testAnObjectCallWithoutDataIsAnError() async throws {
        for body in ["", wrapped("null"), wrapped("[]")] {
            let h = Harness { _, _ in (200, body) }
            let error = await thrown { try await h.client.orders.get("o1") }
            XCTAssertEqual(error?.message, "Shipink answered /orders/o1 without data.")
        }
    }

    func testWrongArgumentsAreNotSent() async throws {
        let h = Harness()
        let noPage = await thrown { try await h.client.orders.list(page: 0) }
        XCTAssertEqual(noPage, .invalidArgument("Shipink: pages start at 1."))
        let bigLimit = await thrown { try await h.client.orders.list(limit: 101) }
        XCTAssertEqual(bigLimit, .invalidArgument("Shipink: limit must be between 1 and 100."))
        let noId = await thrown { try await h.client.trackings.get("") }
        XCTAssertEqual(noId, .invalidArgument("Shipink: an id is required for /trackings."))
        XCTAssertEqual(h.api.calls.count, 0)
        XCTAssertEqual(h.api.tokenCalls.count, 0)
    }
}

final class ResourceTests: XCTestCase {
    func testCreatingAShipmentSendsSnakeCaseAndWaitsLonger() async throws {
        let h = Harness { _, _ in
            (200, wrapped(#"{"id":"s1","tracking":{"id":"t1"},"document":{"labels":[{"process":"ready"}]}}"#))
        }
        let request = ShipmentCreateRequest(
            orderId: "o1", carrierServiceId: "cs1", carrierAccountId: "ca1", direction: Direction.outgoing,
            packages: [.of(weightKg: 1.5, lengthCm: 10, widthCm: 20, heightCm: 30)], createInvoice: false)
        let shipment = try await h.client.shipments.create(request, labelLanguage: "en")

        let call = h.api.calls[0]
        XCTAssertEqual(call.method, "POST")
        XCTAssertEqual(call.path, "/shipments")
        XCTAssertEqual(call.timeout, 60)
        XCTAssertEqual(call.headers["X-Language"], "en")
        XCTAssertEqual(call.headers["Content-Type"], "application/json")
        XCTAssertEqual(
            call.json,
            .object([
                "order_id": .string("o1"), "carrier_service_id": .string("cs1"),
                "carrier_account_id": .string("ca1"), "direction": .string(Direction.outgoing),
                "create_invoice": .bool(false),
                "packages": .array([
                    .object([
                        "weight": .number(1.5), "weight_unit": .string("kg"), "length": .number(10),
                        "width": .number(20), "height": .number(30), "dimension_unit": .string("cm"),
                    ])
                ]),
            ]))
        XCTAssertEqual(shipment.tracking?.id, "t1")
        XCTAssertEqual(shipment.document?.labels?.first?.isReady, true)

        _ = try await h.client.orders.list()
        XCTAssertEqual(h.api.calls[1].timeout, 30)
        XCTAssertNil(h.api.calls[1].headers["X-Language"])
        XCTAssertNil(h.api.calls[1].headers["Content-Type"])
    }

    func testDatesAreSentInUTC() async throws {
        let h = Harness { _, _ in (200, wrapped(#"{"id":"o1"}"#)) }
        _ = try await h.client.orders.create(
            OrderCreateRequest(note: "a/b", placedAt: Date(timeIntervalSince1970: 1_772_589_767.9)))
        XCTAssertEqual(h.api.calls[0].body.contains(#""placed_at":"2026-03-04T02:02:47Z""#), true, h.api.calls[0].body)
        XCTAssertTrue(h.api.calls[0].body.contains(#""note":"a/b""#))
    }

    func testAnUpdateWithNothingSetSendsAnEmptyObject() async throws {
        let h = Harness { _, _ in (200, wrapped(#"{"id":"w1"}"#)) }
        _ = try await h.client.warehouses.update("w1", WarehouseRequest())
        XCTAssertEqual(h.api.calls[0].body, "{}")
    }

    func testRatesAreAList() async throws {
        let h = Harness { _, _ in
            (
                200,
                wrapped(
                    #"[{"id":"r1","carrier_service":{"price":49.9,"provider":"shipink"}},{"id":"r2","carrier_service":{"price":0,"provider":"own"}}]"#
                )
            )
        }
        let rates = try await h.client.rates.calculate(RateRequest(warehouseId: "w1"))
        XCTAssertEqual(h.api.calls[0].method, "POST")
        XCTAssertEqual(h.api.calls[0].body, #"{"warehouse_id":"w1"}"#)
        XCTAssertEqual(rates.map(\.hasPrice), [true, false])
        XCTAssertEqual(rates.map(\.requiresCard), [true, false])
    }

    func testAddressFiltersGoIntoTheQuery() async throws {
        let h = Harness { _, _ in (200, wrapped("[]", total: 0)) }
        _ = try await h.client.addresses.list(name: "Ayşe & Co", phone: "+905551112233", email: "")
        XCTAssertEqual(h.api.calls[0].path, "/addresses?page=1&limit=10&name=Ay%C5%9Fe%20%26%20Co&phone=%2B905551112233")
    }

    func testCarrierServicesOfOneCarrier() async throws {
        let h = Harness { _, _ in (200, wrapped("[]")) }
        _ = try await h.client.carrierServices.list()
        _ = try await h.client.carrierServices.list(carrierId: "yurtiçi")
        XCTAssertEqual(h.api.calls.map(\.path), ["/carrier-services", "/carrier-services?carrier_id=yurti%C3%A7i"])
    }

    func testAllWalksThePagesAsTheLoopGoesOn() async throws {
        let h = Harness { call, _ in
            let page = Int(call.path.split(separator: "=")[1].split(separator: "&")[0])!
            let count = page < 3 ? 100 : 50
            let items = (0..<count).map { #"{"id":"c\#((page - 1) * 100 + $0)"}"# }.joined(separator: ",")
            return (200, wrapped("[\(items)]", total: 250))
        }

        var ids: [String] = []
        for try await card in h.client.cards.all() {
            ids.append(card.id ?? "")
        }
        XCTAssertEqual(ids.count, 250)
        XCTAssertEqual(ids.last, "c249")
        XCTAssertEqual(h.api.calls.map(\.path), ["/cards?page=1&limit=100", "/cards?page=2&limit=100", "/cards?page=3&limit=100"])

        // Stopping early fetches no further page.
        let early = Harness { _, _ in (200, wrapped(#"[{"id":"a"},{"id":"b"}]"#, total: 500)) }
        for try await account in early.client.carrierAccounts.all() {
            XCTAssertEqual(account.id, "a")
            break
        }
        XCTAssertEqual(early.api.calls.count, 1)
    }

    func testAllGivesTheErrorToTheLoop() async throws {
        let h = Harness { _, _ in failure(403, code: "FORBIDDEN") }
        let error = await thrown {
            for try await _ in h.client.orders.all() {}
        }
        XCTAssertEqual(error?.code, "FORBIDDEN")
    }

    func testEveryResourceUsesItsPath() async throws {
        let h = Harness { call, _ in
            (200, wrapped(call.method == "GET" && !call.path.contains("/x") ? "[]" : #"{"id":"x"}"#))
        }
        let c = h.client
        _ = try await c.orders.get("x")
        _ = try await c.orders.create(OrderCreateRequest())
        _ = try await c.orders.delete("x")
        _ = try await c.shipments.list()
        _ = try await c.shipments.get("x")
        _ = try await c.trackings.get("x")
        _ = try await c.addresses.get("x")
        _ = try await c.addresses.create(AddressBookRequest())
        _ = try await c.addresses.update("x", AddressBookRequest())
        _ = try await c.addresses.delete("x")
        _ = try await c.warehouses.list()
        _ = try await c.warehouses.create(WarehouseRequest())
        _ = try await c.warehouses.delete("x")
        _ = try await c.carrierAccounts.list()
        _ = try await c.cards.list()
        XCTAssertEqual(
            h.api.calls.map { "\($0.method) \($0.path)" },
            [
                "GET /orders/x", "POST /orders", "DELETE /orders/x", "GET /shipments?page=1&limit=10",
                "GET /shipments/x", "GET /trackings/x", "GET /addresses/x", "POST /addresses", "PUT /addresses/x",
                "DELETE /addresses/x", "GET /warehouses?page=1&limit=10", "POST /warehouses",
                "DELETE /warehouses/x", "GET /carrier-accounts?page=1&limit=10", "GET /cards?page=1&limit=10",
            ])
    }
}

final class JSONTests: XCTestCase {
    func testTimestamps() {
        let base = Date(timeIntervalSince1970: 1_772_589_767)  // 2026-03-04T02:02:47Z
        XCTAssertEqual(Timestamp.parse("2026-03-04T02:02:47Z"), base)
        XCTAssertEqual(Timestamp.parse("2026-03-04T05:02:47+03:00"), base)
        XCTAssertEqual(Timestamp.parse("2026-03-03T21:32:47-0430"), base)
        XCTAssertEqual(Timestamp.parse("2026-03-04 02:02:47"), base)
        XCTAssertEqual(Timestamp.parse("2026-03-04T02:02:47.5Z"), base.addingTimeInterval(0.5))
        XCTAssertEqual(Timestamp.parse("2026-03-04T02:02Z"), base.addingTimeInterval(-47))
        XCTAssertEqual(Timestamp.parse("2026-03-04"), Date(timeIntervalSince1970: 1_772_582_400))
        XCTAssertEqual(Timestamp.parse("1969-12-31T23:59:59Z"), Date(timeIntervalSince1970: -1))
        XCTAssertEqual(Timestamp.parse("2024-02-29T00:00:00Z"), Date(timeIntervalSince1970: 1_709_164_800))
        for bad in ["", "0001-01-01T00:00:00Z", "2026-13-01", "04.03.2026", "2026-03-04T02", "2026-03-04T02:02:47Zx"] {
            XCTAssertNil(Timestamp.parse(bad), bad)
        }

        XCTAssertEqual(Timestamp.format(base), "2026-03-04T02:02:47Z")
        XCTAssertEqual(Timestamp.format(Date(timeIntervalSince1970: -0.5)), "1969-12-31T23:59:59Z")
        XCTAssertEqual(Timestamp.format(Date(timeIntervalSince1970: 951_782_400)), "2000-02-29T00:00:00Z")
    }

    func testJSONValueKeepsItsShape() throws {
        let text = #"{"a":[1,2.5,"x",true,null],"b":{"c":false}}"#
        let value = try JSONDecoder().decode(JSONValue.self, from: Data(text.utf8))
        XCTAssertEqual(
            value,
            .object([
                "a": .array([.number(1), .number(2.5), .string("x"), .bool(true), .null]),
                "b": .object(["c": .bool(false)]),
            ]))
        XCTAssertEqual(value["b"]?["c"]?.boolValue, false)
        let again = try JSONDecoder().decode(JSONValue.self, from: JSONEncoder().encode(value))
        XCTAssertEqual(again, value)
        XCTAssertEqual(String(decoding: try JSONEncoder().encode(JSONValue.array([.number(3)])), as: UTF8.self), "[3]")
    }

    func testModelsRoundTrip() throws {
        let card = Card(id: "c1", cardNumber: "5555", isDefault: true)
        let data = try Transport.encode(card)
        XCTAssertEqual(try JSONDecoder().decode(JSONValue.self, from: data)["default"], .bool(true))
        XCTAssertEqual(try JSONDecoder().decode(Card.self, from: data), card)

        let customs = ShipmentCustoms(incoterm: "DDP", other: ["value": .number(12)])
        XCTAssertEqual(try JSONDecoder().decode(ShipmentCustoms.self, from: Transport.encode(customs)), customs)

        XCTAssertEqual(ShipmentLabel(process: "ready").isReady, true)
        XCTAssertEqual(ShipmentLabel(process: "pending").isReady, false)
        XCTAssertEqual(PaymentType.codCash, "CODCash")
    }
}
