// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MoleMenuBar",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "MoleMenuBar", targets: ["MoleMenuBar"])
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "MoleMenuBar",
            dependencies: [],
            path: "Sources/MoleMenuBar"
        )
    ]
)
