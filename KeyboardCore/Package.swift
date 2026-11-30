// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "KeyboardCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "KeyboardCore",
            targets: ["KeyboardCore"]
        )
    ],
    targets: [
        .target(
            name: "KeyboardCore"
        ),
        .testTarget(
            name: "KeyboardCoreTests",
            dependencies: ["KeyboardCore"]
        )
    ],
    swiftLanguageVersions: [.v5]
)
