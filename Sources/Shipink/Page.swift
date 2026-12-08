/// One page of a list.
public struct Page<Item: Sendable>: Sendable {
    public let items: [Item]
    /// How many items there are on all pages, when the API says so.
    public let total: Int?
    /// This page's number; the first page is 1.
    public let page: Int
    public let limit: Int

    public init(items: [Item], total: Int?, page: Int, limit: Int) {
        self.items = items
        self.total = total
        self.page = page
        self.limit = limit
    }

    /// Whether there is a page after this one.
    public var hasMore: Bool {
        if let total { return page * limit < total }
        return items.count >= limit
    }
}
