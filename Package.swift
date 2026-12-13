// swift-tools-version: 6.2
import PackageDescription

var targets: [Target] = [
    .target(name: "HuemanBarKit"),
    .executableTarget(name: "HuemanCatalog", dependencies: ["HuemanBarKit"]),
    .testTarget(name: "HuemanBarKitTests", dependencies: ["HuemanBarKit"]),
]

#if os(macOS)
targets.append(.executableTarget(
    name: "HuemanBar",
    dependencies: ["HuemanBarKit"],
    swiftSettings: [.defaultIsolation(MainActor.self)]
))
#endif

let package = Package(name: "HuemanBar", platforms: [.macOS(.v26)], targets: targets)
