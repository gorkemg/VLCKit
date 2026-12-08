// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "VLCKit",
    // LGPL-only build: the binary below contains a macOS slice only
    // (arm64 + x86_64). See LGPL-NOTES.md.
    platforms: [
        .macOS(.v10_13)
    ],
    products: [
        .library(name: "VLCKit", targets: ["VLCKit"])
    ],
    targets: [
        .binaryTarget(
            name: "VLCKit",
            url: "https://github.com/gorkemg/VLCKit/releases/download/4.0.0-a26.lgpl.1/VLCKit-4.0.0-a26-lgpl.xcframework.zip",
            checksum: "7615aac11137ae5b9c2657de9054550057c100622e707ef0eaa3b68e64c529b9"
        )
    ]
)
