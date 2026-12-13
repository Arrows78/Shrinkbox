// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "Shrinkbox",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "Shrinkbox", path: "Sources/Shrinkbox")
    ],
    swiftLanguageModes: [.v6]
)
