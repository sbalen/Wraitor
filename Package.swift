// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Wraitor",
    platforms: [
        .macOS(.v14)
    ],
    targets: [
        .executableTarget(
            name: "Wraitor",
            path: "Sources/Wraitor"
        )
    ]          
)
