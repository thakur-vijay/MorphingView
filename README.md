# MorphingView

A lightweight SwiftUI framework for creating fluid morphing transitions between two pieces of content.

MorphingView combines SwiftUI view composition, an animatable blur progression, compositing, and a SwiftUI stitchable Metal shader to produce a smooth visual transformation between a source view and a destination view.

## Requirements

- iOS 18.0+
- Swift 6.4+
- Xcode 27+
- SwiftUI
- Metal / SwiftUI shader support

## Features

- SwiftUI-native API
- Two public APIs for different usage styles
- Animatable morphing progress
- Configurable blur radius
- Custom stitchable Metal shader for alpha thresholding
- Distributed as a prebuilt XCFramework
- Swift Package Manager binary target support

## Installation

### Swift Package Manager

MorphingView is distributed as a binary Swift Package.

Add the package dependency to your project using the repository URL:

```text
https://github.com/thakur-vijay/MorphingView.git
```

The package exposes the `MorphingView` library product.

After adding the dependency:

```swift
import MorphingView
```

### Direct XCFramework

You can also integrate the generated `MorphingView.xcframework` directly into an Xcode project.

The release artifact contains both iOS and iOS Simulator slices.

## Usage

MorphingView provides two public APIs.

### 1. MorphingView

Use this API when you want to explicitly provide both the source and destination views.

```swift
import SwiftUI
import MorphingView

struct ExampleView: View {
    @State private var isActive = false

    var body: some View {
        MorphingView(
            blurRadius: 8,
            toggle: isActive
        ) {
            Image(systemName: "heart")
                .font(.system(size: 48))
        } to: {
            Image(systemName: "heart.fill")
                .font(.system(size: 48))
        }
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.4)) {
                isActive.toggle()
            }
        }
    }
}
```

When `toggle` is `false`, the `from` content is displayed. When `toggle` is `true`, the `to` content is displayed.

### 2. View Modifier

When the current view should be the source of the morph, the modifier API is more concise.

```swift
import SwiftUI
import MorphingView

struct ExampleView: View {
    @State private var isLiked = false

    var body: some View {
        Image(systemName: "heart")
            .font(.system(size: 48))
            .morphing(
                blurRadius: 8,
                toggle: isLiked
            ) {
                Image(systemName: "heart.fill")
                    .font(.system(size: 48))
            }
            .onTapGesture {
                withAnimation(.easeInOut(duration: 0.4)) {
                    isLiked.toggle()
                }
            }
    }
}
```

The modifier API follows this model:

```text
self → from
 to  → destination
```

## API Reference

### `MorphingView`

```swift
public struct MorphingView<From: View, To: View>: View
```

#### Initializer

```swift
public init(
    blurRadius: CGFloat,
    toggle: Bool,
    @ContentBuilder from: @escaping () -> From,
    @ContentBuilder to: @escaping () -> To
)
```

Parameters:

- `blurRadius`: Maximum blur radius used during the morph.
- `toggle`: Controls whether the source or destination content is active.
- `from`: Source view.
- `to`: Destination view.

### `View.morphing`

```swift
public extension View {
    func morphing<To: View>(
        blurRadius: CGFloat,
        toggle: Bool,
        @ViewBuilder to: @escaping () -> To
    ) -> some View
}
```

The receiving view becomes the source view automatically.

Parameters:

- `blurRadius`: Maximum blur radius used during the morph.
- `toggle`: Controls whether the source or destination content is active.
- `to`: Destination view builder.

## How It Works

The rendering pipeline is intentionally small and SwiftUI-native.

```text
Public API
    │
    ├── MorphingView
    │
    └── View.morphing(...)
            │
            ▼
   MorphingViewContainer
            │
            ▼
     MorphingModifier
            │
            ├── compositingGroup()
            │
            ├── animated blur
            │
            └── SwiftUI layerEffect
                    │
                    ▼
             alphaThreshold
                    │
                    ▼
               Metal shader
```

### Morphing Progress

The internal transition progress is derived from `toggle`:

```swift
progress = toggle ? 1 : 0
```

SwiftUI interpolates this animatable value when the state change is wrapped in a SwiftUI animation.

### Blur Progression

The blur follows a triangular progression so that it is strongest around the midpoint of the transition and returns to zero at both ends.

Conceptually:

```text
progress
0.0 ─────── 0.5 ─────── 1.0
 0          max           0
 blur       blur         blur
```

The effective blur is calculated from the configured `blurRadius` and the current transition progress.

### Metal Shader

`AlphaThreshold.metal` defines a SwiftUI stitchable shader:

```metal
[[stitchable]]
half4 alphaThreshold(
    float2 position,
    SwiftUI::Layer layer
)
```

The shader samples the current SwiftUI layer and applies an alpha threshold. Pixels below the threshold become transparent while pixels meeting the threshold remain opaque.

This shader is used through SwiftUI's `layerEffect` API.

## Animation

MorphingView does not own an animation. The transition is driven by SwiftUI's animation system.

For example:

```swift
withAnimation(.easeInOut(duration: 0.4)) {
    isActive.toggle()
}
```

This separation keeps the component composable with SwiftUI animation APIs.

## Recommended Usage

Use a moderate blur radius and let the animation duration determine the character of the transition.

For example:

```swift
.morphing(
    blurRadius: 8,
    toggle: state
) {
    DestinationView()
}
```

The appropriate blur value depends on the size and visual complexity of the content. Higher values create a softer, more diffuse transition but can also increase rendering cost and reduce visual clarity.

## Testing

The project contains unit tests covering the public API surface and basic construction scenarios.

Current unit-test coverage includes:

- `MorphingView` initialization
- `toggle` enabled and disabled states
- zero blur radius configuration
- different source and destination view types
- `View.morphing(...)` modifier construction
- modifier usage with different destination view types
- basic body evaluation

The actual visual morphing effect is implemented by SwiftUI rendering and a Metal shader, so visual behavior is better validated with UI or snapshot tests rather than attempting to force all rendering behavior into unit tests.

## Project Structure

```text
MorphingView/
├── MorphingView/
│   ├── Internal/
│   │   ├── AlphaThreshold.metal
│   │   ├── MorphingModifier.swift
│   │   └── MorphingViewContainer.swift
│   ├── Public/
│   │   └── MorphingView.swift
│   └── MorphingView.docc/
│       ├── MorphingView.md
│       └── Resources/
├── MorphingViewTests/
│   └── MorphingViewTests.swift
├── MorphingView.xcodeproj/
├── Scripts/
│   ├── build.sh
│   └── release.sh
└── README.md
```

The public API is intentionally small. Rendering implementation details remain internal.

## Building Locally

The repository includes scripts for producing a distributable XCFramework.

Make the scripts executable once:

```bash
chmod +x Scripts/build.sh Scripts/release.sh
```

### Build XCFramework

```bash
./Scripts/build.sh
```

The build script:

1. Cleans previous artifacts.
2. Validates the Xcode and Swift toolchain.
3. Archives the framework for iOS.
4. Archives the framework for iOS Simulator.
5. Creates `MorphingView.xcframework`.
6. Creates `MorphingView.xcframework.zip`.
7. Generates the Swift Package Manager checksum in `checksum.txt`.

Generated artifacts:

```text
MorphingView.xcframework
MorphingView.xcframework.zip
checksum.txt
```

## Creating a Release

The release script builds the XCFramework automatically before publishing the release.

```bash
GH_TOKEN="YOUR_GITHUB_TOKEN" ./Scripts/release.sh 1.0.0
```

The release workflow:

1. Builds the XCFramework.
2. Reads the generated checksum.
3. Clones the public package repository.
4. Updates `Package.swift` with the release URL and checksum.
5. Commits and pushes the updated package manifest.
6. Creates the GitHub release.
7. Uploads the XCFramework archive and checksum.

The package manifest generated by the release process uses a binary target similar to:

```swift
.binaryTarget(
    name: "MorphingView",
    url: "https://github.com/thakur-vijay/MorphingView/releases/download/1.0.0/MorphingView.xcframework.zip",
    checksum: "..."
)
```

## Distribution Model

MorphingView is designed to keep the implementation private while exposing a small SwiftUI-facing API.

The distributed artifact is the compiled XCFramework. Consumers do not need the framework's internal source files to use the library.

```text
Consumer App
     │
     ▼
MorphingView.xcframework
     │
     ├── Public SwiftUI API
     ├── Internal rendering implementation
     └── Metal shader
```

## Design Philosophy

MorphingView intentionally keeps the public surface small:

```text
MorphingView(...)

and

someView.morphing(...)
```

The first API is useful when both source and destination content should be explicitly declared. The modifier API is useful when the current view naturally represents the source state.

The rendering pipeline remains internal so future implementation improvements do not require unnecessary public API changes.

## License

Add the project's license information here.
