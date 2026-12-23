# NotificationClient

A TCA dependency client for local notifications on iOS 17 and later.

- `NotificationClient` is the interface that features import. It holds the `@DependencyClient`, its models, `testValue`, `previewValue` and `.noop`.
- `NotificationClientLive` holds `liveValue`, an actor over `UNUserNotificationCenter`. Only the app target links it.

## Endpoints

| Endpoint | Does |
|---|---|
| `authorization()` | Reads the current permission (`notDetermined`, `denied`, `authorized`, `provisional`, `ephemeral`; `canDeliver`). |
| `requestAuthorization(_:)` | Shows the system prompt the first time and returns whether notifications are allowed. |
| `openSettings()` | Opens the app's notification settings and returns whether they opened. |
| `pending()` | Lists the pending requests this client scheduled. |
| `add(_:)` | Schedules a one-off request at its `fireDate`. A pending request with the same identifier is replaced. |
| `removePending(_:)` | Removes pending requests by identifier. |
| `replacePending(_:with:)` | Removes every pending request of one kind, then adds the given ones. |

An `Identifier` is a `Kind` defined by the app plus a subject, for example `daily-reminder/1800000000`. Any kind reads back, including one that contains `/`.

```swift
extension NotificationClient.Identifier.Kind {
    static let dailyReminder = Self(rawValue: "daily-reminder")
}

try await notificationClient.replacePending(.dailyReminder, with: requests)
```

## History

Versions before 1.0.0 were a client for a notification server: device registration, an inbox, topics and read state. That code is kept on the `server-inbox` branch.
