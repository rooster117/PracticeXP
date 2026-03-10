// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "PracticeXP",
    platforms: [
        .iOS(.v15),
        .macOS(.v12),
        .tvOS(.v15),
        .watchOS(.v8)
    ],
    products: [
        .library(
            name: "PracticeXP",
            targets: ["PracticeXP"]
        ),
    ],
    targets: [
        .target(
            name: "PracticeXP",
            path: "Sources/PracticeXP"
        ),
        .testTarget(
            name: "PracticeXPTests",
            dependencies: ["PracticeXP"],
            path: "Tests/PracticeXPTests"
        ),
    ]
)
