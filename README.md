# Shipink Swift SDK

Swift client for the [Shipink API](https://docs.shipink.io/api): orders, rates, shipments and labels,
tracking, warehouses and carriers.

- Swift 5.9+, `async`/`await`, no dependencies.
- iOS 13, macOS 10.15, tvOS 13, watchOS 6, and Linux.
- Logs in on its own, keeps the token and renews it before it expires.

## Install

In Xcode: **File → Add Package Dependencies…** and enter `https://github.com/shipink/swift-sdk`.

In `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/shipink/swift-sdk", from: "0.1.0")
],
targets: [
    .target(name: "MyApp", dependencies: [.product(name: "Shipink", package: "swift-sdk")])
]
```

## Quick start

```swift
import Shipink

let shipink = ShipinkClient(username: "you@example.com", password: "your-password")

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
guard let rate = rates.first(where: { $0.hasPrice }) else { return }

// 3. The label
let shipment = try await shipink.shipments.create(
    ShipmentCreateRequest(
        orderId: order.id,
        carrierServiceId: rate.carrierService?.id,
        carrierAccountId: rate.carrierAccountId,
        warehouseId: "your-warehouse-id",
        packages: [.of(weightKg: 1, lengthCm: 20, widthCm: 15, heightCm: 10)]),
    labelLanguage: "tr")

print(shipment.document?.labels?.first?.pdf ?? "the label is not ready yet")
```

Make one `ShipinkClient` and keep it. It is safe to use from many tasks at once.

Use `environment: .test` for `https://api.dev.shipink.io`, which has test data and makes no real labels.

## What is in it

| | |
|---|---|
| `orders` | `list` `all` `get` `create` `update` `delete` |
| `shipments` | `list` `all` `get` `create` `delete` |
| `rates` | `calculate` |
| `trackings` | `get` |
| `addresses` | `list` `all` `get` `create` `update` `delete` |
| `warehouses` | `list` `all` `get` `create` `update` `delete` |
| `carriers` | `list` |
| `carrierServices` | `list` |
| `carrierAccounts` | `list` `all` |
| `cards` | `list` `all` |

Every field of every model is optional: the API leaves out what it does not have, and a field
with an unexpected type becomes `nil` instead of failing the whole answer. Values such as payment
types and tracking codes stay `String`; the known ones are in `PaymentType`, `Direction`,
`Incoterm`, `Provider`, `TrackingStatusCode` and `PaymentMethod`.

## Lists

```swift
let page = try await shipink.orders.list(page: 1, limit: 50)   // limit is at most 100
print(page.items.count, page.total ?? 0, page.hasMore)

// Or every item; the next page is fetched when the loop gets there.
for try await order in shipink.orders.all() {
    print(order.id ?? "")
}
```

## Errors

Every call throws `ShipinkError`.

```swift
do {
    let shipment = try await shipink.shipments.create(request)
    print(shipment.id ?? "")
} catch let error as ShipinkError {
    switch error {
    case .api(let api) where api.code == ErrorCode.invalidInput:
        for detail in api.details { print(detail.field, detail.error) }
        print(api.carrierError ?? "")          // what the carrier itself said
    case .api(let api):
        print(api.status, api.code ?? "", api.message)
    case .authentication:
        print("Wrong username or password.")
    case .timeout, .connection:
        // The shipment may exist. Look for it before you send it again.
        break
    case .invalidArgument(let message):
        print(message)
    }
}
```

## Time limits and retries

| | default |
|---|---|
| `timeout` | 30 s for a whole call |
| `shipmentTimeout` | 60 s for `shipments.create`, which waits for the carrier |
| `maxRetries` | 2, after 1 s and 2 s |

A call is sent again only when that is safe: when the API says the carrier is busy
(`CARRIER_UNAVAILABLE`, `SHIPMENT_CARRIER_REQUEST_TIMEOUT`), or when a `GET` fails on the network
or with 502, 503 or 504. A call that ran into its own time limit is never sent again.

Cancelling the `Task` cancels the call.

## Keeping the token between launches

Without a store the token lives in memory, and each launch of the app logs in once. To keep it,
give the client a `TokenStore`. On Apple platforms the Keychain is the place for it:

```swift
import Security
import Shipink

struct KeychainTokenStore: TokenStore {
    private func query(_ key: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "shipink",
            kSecAttrAccount as String: key,
        ]
    }

    func load(key: String) async throws -> StoredToken? {
        var query = query(key)
        query[kSecReturnData as String] = true
        var item: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess, let data = item as? Data else {
            return nil
        }
        return try JSONDecoder().decode(StoredToken.self, from: data)
    }

    func save(_ token: StoredToken, key: String) async throws {
        var item = query(key)
        SecItemDelete(item as CFDictionary)
        item[kSecValueData as String] = try JSONEncoder().encode(token)
        SecItemAdd(item as CFDictionary, nil)
    }
}

let shipink = ShipinkClient(username: username, password: password, tokenStore: KeychainTokenStore())
```

A store that throws is ignored; the client then logs in as if nothing was kept.

## In an app

The SDK logs in with a Shipink username and password. In an app, ask the user for their own and
keep them in the Keychain. Do not build one fixed account's password into an app you hand out:
anyone can read it out of the binary. If the app works for one account only, put a server of
your own between the app and Shipink.

## Develop

```sh
swift test
```

## License

MIT. See [LICENSE](LICENSE).
