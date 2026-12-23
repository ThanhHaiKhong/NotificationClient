import ComposableArchitecture

extension DependencyValues {
    public var notificationClient: NotificationClient {
        get { self[NotificationClient.self] }
        set { self[NotificationClient.self] = newValue }
    }
}

extension NotificationClient: TestDependencyKey {
    public static let previewValue = Self.noop
    public static let testValue = Self()
}

extension NotificationClient {
    public static let noop = Self(
        authorization: { .authorized },
        requestAuthorization: { _ in true },
        openSettings: { true },
        pending: { [] },
        add: { _ in },
        removePending: { _ in }
    )
}
