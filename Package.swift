// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "Mavsdk",
    platforms: [
        .iOS(.v16),
        .macOS(.v13),
    ],
    products: [
        .library(name: "Mavsdk", targets: ["Mavsdk"])
    ],
    targets: [
        .binaryTarget(
            name: "CMavsdk",
            path: "cmavsdk.xcframework"
        ),
        .target(
            name: "Mavsdk",
            dependencies: ["CMavsdk"]
        ),
    ]
)
