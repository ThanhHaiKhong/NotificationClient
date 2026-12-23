import NotificationClient
import Testing

struct IdentifierTests {
    private let dailyReminder = NotificationClient.Identifier.Kind(rawValue: "daily-reminder")

    @Test
    func aRawValueJoinsTheKindAndTheSubjectAndReadsBack() {
        let identifier = NotificationClient.Identifier(kind: dailyReminder, subject: "2026-12-24")

        #expect(identifier.rawValue == "daily-reminder/2026-12-24")
        #expect(NotificationClient.Identifier(rawValue: identifier.rawValue) == identifier)
    }

    @Test
    func aSubjectMayHoldTheSeparator() {
        let identifier = NotificationClient.Identifier(kind: dailyReminder, subject: "deck/42")

        #expect(NotificationClient.Identifier(rawValue: identifier.rawValue) == identifier)
    }

    @Test
    func anEmptySubjectReadsBack() {
        let identifier = NotificationClient.Identifier(rawValue: "daily-reminder/")

        #expect(identifier == NotificationClient.Identifier(kind: dailyReminder, subject: ""))
    }

    @Test(arguments: ["", "reminders/daily", "100%", "a%2Fb", "%/"])
    func anyKindReadsBack(kind: String) {
        let identifier = NotificationClient.Identifier(
            kind: NotificationClient.Identifier.Kind(rawValue: kind),
            subject: "2026-12-24"
        )

        #expect(NotificationClient.Identifier(rawValue: identifier.rawValue) == identifier)
    }

    @Test(arguments: ["daily-reminder", "", "100%zz/2026-12-24", "%41/2026-12-24", "a%2fb/2026-12-24"])
    func aRawValueThisClientDidNotWriteIsNotAnIdentifier(rawValue: String) {
        #expect(NotificationClient.Identifier(rawValue: rawValue) == nil)
    }

    @Test
    func onlyAnAllowedAuthorizationDelivers() {
        let delivering = NotificationClient.Authorization.allCases.filter(\.canDeliver)

        #expect(delivering == [.authorized, .provisional, .ephemeral])
    }
}
