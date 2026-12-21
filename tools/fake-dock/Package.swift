// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "fake-dock",
    platforms: [.macOS(.v14)],
    targets: [.executableTarget(name: "fake-dock")]
)
