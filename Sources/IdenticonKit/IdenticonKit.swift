import CoreGraphics
import Foundation
import IdenticonRendererObjC

public enum IdenticonKit {
    /// Generate a GitHub-style identicon CGImage.
    /// - Parameters:
    ///   - seed: Username/user id string.
    ///   - size: Output size in pixels. Default matches GitHub's 420.
    public static func makeCGImage(seed: String, size: Int = 420) -> CGImage? {
        guard size > 0 else { return nil }
        return IdenticonCreateCGImage(seed, size_t(size))
    }
}

