import CoreGraphics
import Foundation

#if canImport(SwiftUI)
import SwiftUI
#endif

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

public extension IdenticonKit {
    #if canImport(UIKit)
    /// Generate a GitHub-style identicon as a UIImage.
    static func makeUIImage(seed: String, size: Int = 420, scale: CGFloat = UIScreen.main.scale) -> UIImage? {
        guard let cgImage = makeCGImage(seed: seed, size: size) else { return nil }
        return UIImage(cgImage: cgImage, scale: scale, orientation: .up)
    }
    #elseif canImport(AppKit)
    /// Generate a GitHub-style identicon as an NSImage.
    static func makeNSImage(seed: String, size: Int = 420) -> NSImage? {
        guard let cgImage = makeCGImage(seed: seed, size: size) else { return nil }
        let image = NSImage(cgImage: cgImage, size: NSSize(width: size, height: size))
        return image
    }
    #endif
}

#if canImport(SwiftUI)
public struct IdenticonView: View {
    private let seed: String
    private let size: Int

    public init(seed: String, size: Int = 420) {
        self.seed = seed
        self.size = size
    }

    public var body: some View {
        Group {
            if let cgImage = IdenticonKit.makeCGImage(seed: seed, size: size) {
                Image(decorative: cgImage, scale: 1)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
            } else {
                Color.clear
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityLabel(Text("Identicon"))
    }
}
#endif

