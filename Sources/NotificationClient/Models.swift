import Foundation

extension NotificationClient {
    public enum Authorization: Sendable, Equatable, CaseIterable {
        case notDetermined
        case denied
        case authorized
        case provisional
        case ephemeral

        public var canDeliver: Bool {
            switch self {
                case .authorized, .provisional, .ephemeral: true
                case .notDetermined, .denied: false
            }
        }
    }

    public struct AuthorizationOptions: OptionSet, Sendable, Hashable {
        public let rawValue: Int

        public init(rawValue: Int) {
            self.rawValue = rawValue
        }

        public static let alert = Self(rawValue: 1 << 0)
        public static let sound = Self(rawValue: 1 << 1)
        public static let badge = Self(rawValue: 1 << 2)
    }

    public struct Identifier: Sendable, Hashable {
        public struct Kind: RawRepresentable, Sendable, Hashable {
            public let rawValue: String

            public init(rawValue: String) {
                self.rawValue = rawValue
            }
        }

        private static let separator: Character = "/"
        private static let kindEscapes: [(character: String, code: String)] = [
            ("%", "%25"),
            (String(separator), "%2F"),
        ]

        public let kind: Kind
        public let subject: String

        public init(
            kind: Kind,
            subject: String
        ) {
            self.kind = kind
            self.subject = subject
        }

        public init?(rawValue: String) {
            guard
                let separatorIndex = rawValue.firstIndex(of: Self.separator),
                let kind = Self.kind(escaped: rawValue[..<separatorIndex])
            else { return nil }
            self.kind = kind
            self.subject = String(rawValue[rawValue.index(after: separatorIndex)...])
        }

        public var rawValue: String {
            "\(Self.escaped(kind))\(Self.separator)\(subject)"
        }

        private static func kind(escaped: Substring) -> Kind? {
            guard let decoded = escaped.removingPercentEncoding else { return nil }
            let kind = Kind(rawValue: decoded)
            let isWrittenByThisClient = Self.escaped(kind) == escaped
            return isWrittenByThisClient ? kind : nil
        }

        private static func escaped(_ kind: Kind) -> String {
            kindEscapes.reduce(kind.rawValue) { escaped, escape in
                escaped.replacingOccurrences(of: escape.character, with: escape.code)
            }
        }
    }

    public struct Request: Sendable, Equatable {
        public var identifier: Identifier
        public var title: String?
        public var body: String
        public var fireDate: Date

        public init(
            identifier: Identifier,
            title: String? = nil,
            body: String,
            fireDate: Date
        ) {
            self.identifier = identifier
            self.title = title
            self.body = body
            self.fireDate = fireDate
        }
    }
}
