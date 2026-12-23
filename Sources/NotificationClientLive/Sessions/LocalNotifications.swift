import NotificationClient
import UIKit
import UserNotifications

actor LocalNotifications {
    private var center: UNUserNotificationCenter {
        .current()
    }

    func authorization() async -> NotificationClient.Authorization {
        let settings = await center.notificationSettings()
        return NotificationClient.Authorization(settings.authorizationStatus)
    }

    func requestAuthorization(_ options: NotificationClient.AuthorizationOptions) async throws -> Bool {
        try await center.requestAuthorization(options: UNAuthorizationOptions(options))
    }

    @MainActor
    func openSettings() async -> Bool {
        guard let url = URL(string: UIApplication.openNotificationSettingsURLString) else { return false }
        return await UIApplication.shared.open(url)
    }

    func pending() async -> [NotificationClient.Request] {
        await center.pendingNotificationRequests().compactMap(NotificationClient.Request.init)
    }

    func add(_ request: NotificationClient.Request) async throws {
        try await center.add(UNNotificationRequest(request, calendar: .current))
    }

    func removePending(_ identifiers: [NotificationClient.Identifier]) {
        center.removePendingNotificationRequests(withIdentifiers: identifiers.map(\.rawValue))
    }
}
