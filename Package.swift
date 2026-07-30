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
            url: "https://github.com/thakur-vijay/MorphingView/releases/download/1.0.7/MorphingKit.xcframework.zip",
            checksum: "55ac840828835547f979195e88c139a159cd1d2495a70426e96c951e48a46bbf"
        )
    ],

    swiftLanguageModes: [.v6]
)
