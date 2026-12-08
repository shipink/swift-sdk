// Values the API uses in text fields. The fields stay `String`, so a value the SDK does not know yet
// is still readable.

/// Values of ShipmentPayment.type and RateRequest.paymentType.
public enum PaymentType {
    /// Shipping is paid by the sender (default).
    public static let sender = "Sender"
    /// Shipping is paid by the recipient.
    public static let recipient = "Recipient"
    /// Cash on delivery, collected in cash.
    public static let codCash = "CODCash"
    /// Cash on delivery, collected by card.
    public static let codCredit = "CODCredit"
}

/// Values of a shipment's direction.
public enum Direction {
    /// Standard delivery.
    public static let outgoing = "outgoing"
    /// Return shipment.
    public static let incoming = "incoming"
}

/// Delivery terms for international shipments.
public enum Incoterm {
    /// The sender pays duties and taxes.
    public static let ddp = "DDP"
    /// The recipient pays duties and taxes.
    public static let dap = "DAP"
}

/// Values of a rate's or carrier account's provider.
public enum Provider {
    /// Shipink's agreement: charged to your balance or card.
    public static let shipink = "shipink"
    /// Your own contract with the carrier.
    public static let user = "user"
}

/// Tracking status codes.
public enum TrackingStatusCode {
    /// Created, not yet handed to the carrier.
    public static let pending = "pending"
    /// Handed to the carrier.
    public static let inTransit = "in-transit"
    /// Out for delivery.
    public static let inDelivery = "in-delivery"
    /// An attempt failed or it waits at a branch; delivery continues.
    public static let delayed = "delayed"
    public static let delivered = "delivered"
    /// Lost or cannot be delivered to either party (final).
    public static let undelivered = "undelivered"
    public static let returned = "returned"
    public static let canceled = "canceled"
    /// Carrier status not yet mapped.
    public static let unknown = "unknown"
}

/// Order payment methods.
public enum PaymentMethod {
    public static let creditCard = "credit-card"
    public static let bankTransfer = "bank-transfer"
    public static let cashOnDelivery = "cash-on-delivery"
}
