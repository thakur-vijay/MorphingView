// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "MorphingView",

    products: [
        .library(
            name: "MorphingView",
            targets: ["MorphingKit"]
        ),
    ],

    targets: [
        .binaryTarget(
            name: "MorphingKit",
            url: "https://github.com/thakur-vijay/MorphingView/releases/download/1.0.8/MorphingKit.xcframework.zip",
            checksum: "5d210b162fb5a93f14d22e068af7b3f629bcee87ea6446563228c34454dcce30"
        )
    ],

    swiftLanguageModes: [.v6]
)
