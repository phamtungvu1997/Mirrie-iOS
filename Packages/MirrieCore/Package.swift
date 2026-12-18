// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MirrieCore",
    platforms: [
        .iOS(.v18)
    ],
    products: [
        .library(
            name: "MirrieCore",
            targets: ["MirrieCore"]
        )
    ],
    targets: [
        .target(
            name: "MirrieCore",
            path: "Sources/MirrieCore",
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        ),
        .testTarget(
            name: "MirrieCoreTests",
            dependencies: ["MirrieCore"],
            path: "Tests/MirrieCoreTests",
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        )
    ]
)
