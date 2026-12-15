// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "KeyFlow",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "KeyFlow",
            path: "Sources/KeyFlow",
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("SwiftUI"),
                .linkedFramework("AVFoundation"),
                .linkedFramework("CoreAudio"),
                .linkedFramework("AudioToolbox"),
                .linkedFramework("Carbon")
            ]
        )
    ]
)
