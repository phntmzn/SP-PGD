// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "PinkGreenGradient",
    platforms: [
        .macOS(.v13),
    ],
    products: [
        .executable(
            name: "PinkGreenGradient",
            targets: ["PinkGreenGradient"]
        ),
    ],
    targets: [
        .executableTarget(
            name: "PinkGreenGradient",
            linkerSettings: [
                .linkedFramework("SwiftUI"),
                .linkedFramework("AppKit"),
            ]
        ),
    ]
)
