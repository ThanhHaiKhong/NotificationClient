import ComposableArchitecture

@DependencyClient
public struct NotificationClient: Sendable {
    public var authorization: @Sendable () async -> Authorization = { .notDetermined }
    public var requestAuthorization: @Sendable (_ options: AuthorizationOptions) async throws -> Bool
    public var openSettings: @Sendable () async -> Bool = { false }
    public var pending: @Sendable () async -> [Request] = { [] }
    public var add: @Sendable (_ request: Request) async throws -> Void
    public var removePending: @Sendable (_ identifiers: [Identifier]) async -> Void
}

extension NotificationClient {
    public func replacePending(
        _ kind: Identifier.Kind,
        with requests: [Request]
    ) async throws {
        let stale = await pending().map(\.identifier).filter { $0.kind == kind }
        await removePending(stale)
        for request in requests {
            try await add(request)
        }
    }
}
