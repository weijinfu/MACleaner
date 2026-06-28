// swift-tools-version: 5.10

import PackageDescription

let package = Package(
    name: "MACleaner",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(
            name: "MACleaner",
            targets: ["MACleanerApp"]
        ),
        .library(
            name: "MACleanerCore",
            targets: ["MACleanerCore"]
        )
    ],
    targets: [
        .executableTarget(
            name: "MACleanerApp",
            dependencies: ["MACleanerCore"],
            path: "MACleanerApp",
            exclude: ["Resources"]
        ),
        .target(
            name: "MACleanerCore",
            path: "MACleanerCore"
        ),
        .testTarget(
            name: "MACleanerTests",
            dependencies: ["MACleanerCore"],
            path: "MACleanerTests"
        )
    ]
)
