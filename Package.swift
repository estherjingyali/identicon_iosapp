// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "github-pfp",
    platforms: [
        .macOS(.v13),
        .iOS(.v16)
    ],
    products: [
        .library(name: "IdenticonKit", targets: ["IdenticonKit"]),
        .executable(name: "IdenticonDemo", targets: ["IdenticonDemo"])
    ],
    targets: [
        .target(
            name: "IdenticonRendererObjC",
            publicHeadersPath: "include"
        ),
        .target(
            name: "IdenticonKit",
            dependencies: ["IdenticonRendererObjC"]
        ),
        .executableTarget(
            name: "IdenticonDemo",
            dependencies: ["IdenticonKit"]
        )
    ]
)

