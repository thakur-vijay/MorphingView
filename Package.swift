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
            url: "https://github.com/thakur-vijay/MorphingView/releases/download/1.0.6/MorphingKit.xcframework.zip",
            checksum: "841043c246e1354fa088b05220bd24e545e780e3a574c370af615fd4c414442c"
        )
    ],

    swiftLanguageModes: [.v6]
)
