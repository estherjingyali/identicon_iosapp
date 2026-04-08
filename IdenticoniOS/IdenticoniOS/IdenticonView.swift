import SwiftUI

struct IdenticonView: View {
    let seed: String
    let size: Int

    init(seed: String, size: Int = 420) {
        self.seed = seed
        self.size = size
    }

    var body: some View {
        Group {
            if let cgImage = IdenticonKit.makeTransparentCGImage(seed: seed, size: size) {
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

