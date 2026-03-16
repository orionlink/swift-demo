// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SwiftDemo",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .executable(name: "demo", targets: ["Demo"])
    ],
    targets: [
        .executableTarget(
            name: "Demo",
            path: "Sources"
        )
    ]
)
