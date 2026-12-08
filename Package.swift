// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Shipink",
    platforms: [.iOS(.v13), .macOS(.v10_15), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "Shipink", targets: ["Shipink"])
    ],
    targets: [
        .target(name: "Shipink"),
        .testTarget(name: "ShipinkTests", dependencies: ["Shipink"]),
    ]
)
