# IdenticonKit (GitHub-style Identicons)

Generate GitHub-styled identicons from a string seed.

![Demo](output.gif)

- Core renderer: Objective-C + CoreGraphics (`IdenticonRendererObjC`) returning `CGImage`
- Swift wrapper: `IdenticonKit`
- Demos:
  - SwiftUI macOS demo app: `IdenticonDemo` (Swift Package executable)
  - iOS SwiftUI app project: `IdenticoniOS/`

## Run the SwiftUI demo (macOS)

From the repository root:

```bash
swift run IdenticonDemo
```

## Use as a library (Swift Package)

```swift
import IdenticonKit

let image = IdenticonKit.makeCGImage(seed: "octocat", size: 420)
```

## Use in SwiftUI

```swift
import IdenticonKit
import SwiftUI

struct ProfileIcon: View {
    let seed: String

    var body: some View {
        IdenticonView(seed: seed, size: 420)
            .frame(width: 128, height: 128)
    }
}
```
