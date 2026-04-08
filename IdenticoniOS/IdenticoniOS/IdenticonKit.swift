import CoreGraphics
import Foundation

enum IdenticonKit {
    static func makeCGImage(seed: String, size: Int = 420) -> CGImage? {
        guard size > 0 else { return nil }
        return IdenticonCreateCGImage(seed, size_t(size))
    }

    static func makeTransparentCGImage(seed: String, size: Int = 420) -> CGImage? {
        guard size > 0 else { return nil }
        return IdenticonCreateTransparentCGImage(seed, size_t(size))
    }
}

