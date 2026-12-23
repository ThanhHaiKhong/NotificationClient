import ComposableArchitecture
import NotificationClient

extension NotificationClient: DependencyKey {
    public static let liveValue: NotificationClient = {
        let notifications = LocalNotifications()
        return NotificationClient(
            authorization: { await notifications.authorization() },
            requestAuthorization: { try await notifications.requestAuthorization($0) },
            openSettings: { await notifications.openSettings() },
            pending: { await notifications.pending() },
            add: { try await notifications.add($0) },
            removePending: { await notifications.removePending($0) }
        )
    }()
}
