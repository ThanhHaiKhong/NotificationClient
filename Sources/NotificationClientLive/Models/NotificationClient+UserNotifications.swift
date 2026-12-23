import Foundation
import NotificationClient
import UserNotifications

extension NotificationClient.Authorization {
    init(_ status: UNAuthorizationStatus) {
        switch status {
            case .notDetermined: self = .notDetermined
            case .denied: self = .denied
            case .authorized: self = .authorized
            case .provisional: self = .provisional
            case .ephemeral: self = .ephemeral
            @unknown default: self = .denied
        }
    }
}

extension UNAuthorizationOptions {
    private static let matches: [(NotificationClient.AuthorizationOptions, UNAuthorizationOptions)] = [
        (.alert, .alert),
        (.sound, .sound),
        (.badge, .badge),
    ]

    init(_ options: NotificationClient.AuthorizationOptions) {
        let requested = Self.matches.filter { options.contains($0.0) }.map(\.1)
        self.init(requested)
    }
}

extension UNNotificationRequest {
    private static let triggerComponents: Set<Calendar.Component> = [
        .year, .month, .day, .hour, .minute, .second,
    ]

    convenience init(
        _ request: NotificationClient.Request,
        calendar: Calendar
    ) {
        self.init(
            identifier: request.identifier.rawValue,
            content: Self.content(of: request),
            trigger: Self.trigger(firingAt: request.fireDate, calendar: calendar)
        )
    }

    private static func content(of request: NotificationClient.Request) -> UNNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = request.title ?? ""
        content.body = request.body
        content.sound = .default
        return content
    }

    private static func trigger(
        firingAt date: Date,
        calendar: Calendar
    ) -> UNCalendarNotificationTrigger {
        let moment = calendar.dateComponents(triggerComponents, from: date)
        return UNCalendarNotificationTrigger(dateMatching: moment, repeats: false)
    }
}

extension NotificationClient.Request {
    init?(_ request: UNNotificationRequest) {
        guard
            let identifier = NotificationClient.Identifier(rawValue: request.identifier),
            let trigger = request.trigger as? UNCalendarNotificationTrigger,
            let fireDate = trigger.nextTriggerDate()
        else { return nil }
        let title = request.content.title
        self.init(
            identifier: identifier,
            title: title.isEmpty ? nil : title,
            body: request.content.body,
            fireDate: fireDate
        )
    }
}
