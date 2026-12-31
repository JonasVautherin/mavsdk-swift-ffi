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
            dependencies: ["CMavsdk"],
            // What the statically linked MAVSDK and its dependencies pull in:
            // the C++ runtime, zlib and the resolver for curl, and the system
            // frameworks curl reaches for on Apple platforms. LDAP is macOS
            // only — there is no such framework on iOS, where curl is built
            // without it.
            linkerSettings: [
                .linkedLibrary("c++"),
                .linkedLibrary("z"),
                .linkedLibrary("resolv"),
                .linkedFramework("Security"),
                .linkedFramework("CoreFoundation"),
                .linkedFramework("SystemConfiguration"),
                .linkedFramework("LDAP", .when(platforms: [.macOS])),
            ]
        ),
    ]
)
