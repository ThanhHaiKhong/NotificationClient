import ComposableArchitecture
import Foundation
import NotificationClient
import Testing

struct ReplacePendingTests {
    private struct AddFailed: Error {}

    private let dailyReminder = NotificationClient.Identifier.Kind(rawValue: "daily-reminder")
    private let todoReminder = NotificationClient.Identifier.Kind(rawValue: "todo-reminder")

    @Test
    func onlyThePendingRequestsOfTheKindAreReplaced() async throws {
        let kept = request(todoReminder, "todo-1")
        let stale = [request(dailyReminder, "day-1"), request(dailyReminder, "day-2")]
        let fresh = [request(dailyReminder, "day-2"), request(dailyReminder, "day-3")]
        let pending = LockIsolated(stale + [kept])
        var client = NotificationClient.noop
        client.pending = { pending.value }
        client.removePending = { identifiers in
            pending.withValue { $0.removeAll { identifiers.contains($0.identifier) } }
        }
        client.add = { request in pending.withValue { $0.append(request) } }

        try await client.replacePending(dailyReminder, with: fresh)

        #expect(pending.value == [kept] + fresh)
    }

    @Test
    func aFailedAddIsThrown() async {
        var client = NotificationClient.noop
        client.add = { _ in throw AddFailed() }

        await #expect(throws: AddFailed.self) {
            try await client.replacePending(dailyReminder, with: [request(dailyReminder, "day-1")])
        }
    }

    private func request(
        _ kind: NotificationClient.Identifier.Kind,
        _ subject: String
    ) -> NotificationClient.Request {
        NotificationClient.Request(
            identifier: NotificationClient.Identifier(kind: kind, subject: subject),
            body: subject,
            fireDate: Date(timeIntervalSince1970: 0)
        )
    }
}
