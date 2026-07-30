// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "MorphingView",

    products: [
        .library(
            name: "MorphingView",
            targets: ["MorphingView"]
        ),
    ],

    targets: [
        .binaryTarget(
            name: "MorphingView",
            url: "https://github.com/thakur-vijay/MorphingView/releases/download/1.0.5/MorphingView.xcframework.zip",
            checksum: "324f0a236418d18e835b69ef463221c548f93c8999dfe86f0c121dba01642e44"
        )
    ],

    swiftLanguageModes: [.v6]
)
