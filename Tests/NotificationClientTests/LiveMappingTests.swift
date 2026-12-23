import Foundation
import NotificationClient
import Testing
import UserNotifications

@testable import NotificationClientLive

struct LiveMappingTests {
    private static let secondsPerDay: TimeInterval = 86_400
    private static let aDayAheadToTheSecond = Date(
        timeIntervalSince1970: (Date.now.timeIntervalSince1970 + secondsPerDay).rounded(.down)
    )

    private let calendar = Calendar.current
    private let request = NotificationClient.Request(
        identifier: NotificationClient.Identifier(
            kind: NotificationClient.Identifier.Kind(rawValue: "daily-reminder"),
            subject: "2026-12-24"
        ),
        body: "12 cards are due today.",
        fireDate: Self.aDayAheadToTheSecond
    )

    @Test
    func aRequestBecomesAOneOffCalendarNotification() throws {
        let scheduled = UNNotificationRequest(request, calendar: calendar)
        let trigger = try #require(scheduled.trigger as? UNCalendarNotificationTrigger)

        #expect(scheduled.identifier == "daily-reminder/2026-12-24")
        #expect(scheduled.content.title.isEmpty)
        #expect(scheduled.content.body == request.body)
        #expect(scheduled.content.sound != nil)
        #expect(trigger.repeats == false)
        #expect(trigger.nextTriggerDate() == request.fireDate)
    }

    @Test
    func aPendingNotificationReadsBackAsTheRequest() {
        var titled = request
        titled.title = "CARDs"

        #expect(NotificationClient.Request(UNNotificationRequest(request, calendar: calendar)) == request)
        #expect(NotificationClient.Request(UNNotificationRequest(titled, calendar: calendar)) == titled)
    }

    @Test
    func aNotificationThisClientDidNotScheduleIsLeftOut() {
        let content = UNMutableNotificationContent()
        let foreign = UNNotificationRequest(identifier: "no-kind", content: content, trigger: nil)
        let interval = UNNotificationRequest(
            identifier: request.identifier.rawValue,
            content: content,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: 60, repeats: false)
        )

        #expect(NotificationClient.Request(foreign) == nil)
        #expect(NotificationClient.Request(interval) == nil)
    }

    @Test(arguments: [
        (UNAuthorizationStatus.notDetermined, NotificationClient.Authorization.notDetermined),
        (.denied, .denied),
        (.authorized, .authorized),
        (.provisional, .provisional),
        (.ephemeral, .ephemeral),
    ])
    func eachSystemStatusHasItsAuthorization(
        status: UNAuthorizationStatus,
        authorization: NotificationClient.Authorization
    ) {
        #expect(NotificationClient.Authorization(status) == authorization)
    }

    @Test
    func eachOptionAsksForItsSystemOption() {
        let none: NotificationClient.AuthorizationOptions = []
        let all: NotificationClient.AuthorizationOptions = [.alert, .sound, .badge]
        let sound: NotificationClient.AuthorizationOptions = .sound

        #expect(UNAuthorizationOptions(none) == [])
        #expect(UNAuthorizationOptions(all) == [.alert, .sound, .badge])
        #expect(UNAuthorizationOptions(sound) == [.sound])
    }
}
