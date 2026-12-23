// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "NotificationClient",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .singleTargetLibrary("NotificationClient"),
        .singleTargetLibrary("NotificationClientLive"),
    ],
    dependencies: [
        .package(
            url: "https://github.com/pointfreeco/swift-composable-architecture.git",
            from: "1.25.5"
        )
    ],
    targets: [
        .target(
            name: "NotificationClient",
            dependencies: [
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture")
            ]
        ),
        .target(
            name: "NotificationClientLive",
            dependencies: [
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
                "NotificationClient",
            ]
        ),
        .testTarget(
            name: "NotificationClientTests",
            dependencies: [
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
                "NotificationClient",
                "NotificationClientLive",
            ]
        ),
    ]
)

extension Product {
    static func singleTargetLibrary(_ name: String) -> Product {
        .library(name: name, targets: [name])
    }
}
