import Foundation

/// Any JSON value. Used where the API's answer has no fixed shape.
public enum JSONValue: Codable, Sendable, Equatable {
    case null
    case bool(Bool)
    case number(Double)
    case string(String)
    case array([JSONValue])
    case object([String: JSONValue])

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .null
        } else if let value = try? container.decode(Bool.self) {
            self = .bool(value)
        } else if let value = try? container.decode(Double.self) {
            self = .number(value)
        } else if let value = try? container.decode(String.self) {
            self = .string(value)
        } else if let value = try? container.decode([JSONValue].self) {
            self = .array(value)
        } else {
            self = .object(try container.decode([String: JSONValue].self))
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .null: try container.encodeNil()
        case .bool(let value): try container.encode(value)
        case .number(let value):
            // Whole numbers are written without a fraction.
            if value.rounded() == value, abs(value) < 9_007_199_254_740_992 {
                try container.encode(Int64(value))
            } else {
                try container.encode(value)
            }
        case .string(let value): try container.encode(value)
        case .array(let value): try container.encode(value)
        case .object(let value): try container.encode(value)
        }
    }

    public var stringValue: String? {
        if case .string(let value) = self { return value }
        return nil
    }

    public var doubleValue: Double? {
        if case .number(let value) = self { return value }
        return nil
    }

    public var boolValue: Bool? {
        if case .bool(let value) = self { return value }
        return nil
    }

    public var arrayValue: [JSONValue]? {
        if case .array(let value) = self { return value }
        return nil
    }

    public var objectValue: [String: JSONValue]? {
        if case .object(let value) = self { return value }
        return nil
    }

    /// The member of an object, or nil.
    public subscript(key: String) -> JSONValue? { objectValue?[key] }
}

/// A coding key for any name.
struct AnyKey: CodingKey, ExpressibleByStringLiteral {
    let stringValue: String
    var intValue: Int? { nil }

    init(_ name: String) { stringValue = name }
    init?(stringValue: String) { self.stringValue = stringValue }
    init?(intValue: Int) { return nil }
    init(stringLiteral value: String) { stringValue = value }
}

// The API is not strict about types: a number may arrive as text, a missing list as null. These
// readers give nil for anything that does not fit, so one odd field never fails a whole answer.
extension KeyedDecodingContainer {
    func string(_ key: Key) -> String? {
        if let value = try? decodeIfPresent(String.self, forKey: key) { return value }
        if let value = try? decodeIfPresent(Int64.self, forKey: key) { return String(value) }
        if let value = try? decodeIfPresent(Double.self, forKey: key) { return String(value) }
        return nil
    }

    func int(_ key: Key) -> Int? {
        if let value = try? decodeIfPresent(Int.self, forKey: key) { return value }
        if let value = try? decodeIfPresent(Double.self, forKey: key) {
            return value.rounded() == value && abs(value) < 9_007_199_254_740_992 ? Int(value) : nil
        }
        if let value = try? decodeIfPresent(String.self, forKey: key) { return Int(value) }
        return nil
    }

    func double(_ key: Key) -> Double? {
        if let value = try? decodeIfPresent(Double.self, forKey: key) { return value }
        if let value = try? decodeIfPresent(String.self, forKey: key) { return Double(value) }
        return nil
    }

    func bool(_ key: Key) -> Bool? {
        if let value = try? decodeIfPresent(Bool.self, forKey: key) { return value }
        if let value = try? decodeIfPresent(String.self, forKey: key) {
            return value == "true" ? true : value == "false" ? false : nil
        }
        return nil
    }

    func date(_ key: Key) -> Date? {
        guard let value = try? decodeIfPresent(String.self, forKey: key) else { return nil }
        return Timestamp.parse(value)
    }

    func json(_ key: Key) -> JSONValue? {
        guard let value = try? decodeIfPresent(JSONValue.self, forKey: key), value != .null else { return nil }
        return value
    }

    func object<T: Decodable>(_ key: Key) -> T? {
        try? decodeIfPresent(T.self, forKey: key)
    }

    func list<T: Decodable>(_ key: Key) -> [T]? {
        guard var items = try? nestedUnkeyedContainer(forKey: key) else { return nil }
        return readItems(&items)
    }
}

/// Reads the items that fit and skips the rest.
func readItems<T: Decodable>(_ items: inout UnkeyedDecodingContainer) -> [T] {
    var out: [T] = []
    if let count = items.count { out.reserveCapacity(count) }
    while !items.isAtEnd {
        if let item = try? items.decode(T.self) {
            out.append(item)
        } else if (try? items.decode(JSONValue.self)) == nil {
            break  // could not step over it
        }
    }
    return out
}

/// A list that is empty when the value is not a list.
struct LenientArray<T: Decodable>: Decodable {
    var items: [T] = []

    init(from decoder: Decoder) throws {
        guard var container = try? decoder.unkeyedContainer() else { return }
        items = readItems(&container)
    }
}

/// Decodes from anything and keeps nothing.
struct Ignored: Decodable {
    init(from decoder: Decoder) throws {}
}

/// The API's timestamps: `2024-05-01T10:20:30Z`, with or without fraction and offset.
enum Timestamp {
    static func parse(_ text: String) -> Date? {
        let s = Array(text.utf8)
        guard s.count >= 10, let year = number(s, 0, 4), s[4] == dash, let month = number(s, 5, 2), s[7] == dash,
            let day = number(s, 8, 2), year > 1, (1...12).contains(month), (1...31).contains(day)
        else { return nil }  // year 1 is Go's zero time: no date

        var hour = 0, minute = 0, second = 0, offset = 0
        var fraction = 0.0
        if s.count > 10 {
            guard s[10] == 0x54 || s[10] == 0x74 || s[10] == 0x20, s.count >= 16, let h = number(s, 11, 2),
                s[13] == colon, let m = number(s, 14, 2)
            else { return nil }
            hour = h
            minute = m
            var i = 16
            if i < s.count, s[i] == colon {
                guard let sec = number(s, i + 1, 2) else { return nil }
                second = sec
                i += 3
            }
            if i < s.count, s[i] == 0x2E || s[i] == 0x2C {
                i += 1
                var scale = 0.1
                while i < s.count, s[i] >= 0x30, s[i] <= 0x39 {
                    fraction += Double(s[i] - 0x30) * scale
                    scale /= 10
                    i += 1
                }
            }
            if i < s.count {
                if s[i] == 0x5A || s[i] == 0x7A {
                    i += 1
                } else if s[i] == 0x2B || s[i] == dash {
                    let sign = s[i] == dash ? -1 : 1
                    guard let hours = number(s, i + 1, 2) else { return nil }
                    var minutes = 0
                    i += 3
                    if i < s.count, s[i] == colon { i += 1 }
                    if i < s.count {
                        guard let m = number(s, i, 2) else { return nil }
                        minutes = m
                        i += 2
                    }
                    offset = sign * (hours * 3600 + minutes * 60)
                }
            }
            guard i == s.count else { return nil }
        }

        let seconds = daysFromCivil(year, month, day) * 86400 + hour * 3600 + minute * 60 + second - offset
        return Date(timeIntervalSince1970: Double(seconds) + fraction)
    }

    /// UTC, whole seconds.
    static func format(_ date: Date) -> String {
        let total = Int(date.timeIntervalSince1970.rounded(.down))
        let days = total >= 0 ? total / 86400 : (total - 86399) / 86400
        let rest = total - days * 86400
        let (year, month, day) = civilFromDays(days)
        return "\(pad(year, 4))-\(pad(month, 2))-\(pad(day, 2))T\(pad(rest / 3600, 2)):\(pad(rest / 60 % 60, 2)):\(pad(rest % 60, 2))Z"
    }

    private static let dash: UInt8 = 0x2D
    private static let colon: UInt8 = 0x3A

    private static func number(_ s: [UInt8], _ start: Int, _ length: Int) -> Int? {
        guard start + length <= s.count else { return nil }
        var value = 0
        for byte in s[start..<start + length] {
            guard byte >= 0x30, byte <= 0x39 else { return nil }
            value = value * 10 + Int(byte - 0x30)
        }
        return value
    }

    private static func pad(_ value: Int, _ width: Int) -> String {
        let text = String(value)
        return text.count >= width ? text : String(repeating: "0", count: width - text.count) + text
    }

    private static func daysFromCivil(_ year: Int, _ month: Int, _ day: Int) -> Int {
        let y = month <= 2 ? year - 1 : year
        let era = (y >= 0 ? y : y - 399) / 400
        let yoe = y - era * 400
        let doy = (153 * (month + (month > 2 ? -3 : 9)) + 2) / 5 + day - 1
        let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
        return era * 146097 + doe - 719468
    }

    private static func civilFromDays(_ days: Int) -> (Int, Int, Int) {
        let z = days + 719468
        let era = (z >= 0 ? z : z - 146096) / 146097
        let doe = z - era * 146097
        let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365
        let doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
        let mp = (5 * doy + 2) / 153
        let day = doy - (153 * mp + 2) / 5 + 1
        let month = mp < 10 ? mp + 3 : mp - 9
        return (yoe + era * 400 + (month <= 2 ? 1 : 0), month, day)
    }
}
