import SwiftUI

struct ContentView: View {
    @State private var seed: String = "220007636"
    @State private var size: Double = 420
    @State private var shareItem: ShareItem?

    private var pixelSize: Int { Int(size.rounded()) }
    private let previewPointSize: CGFloat = 220
    private let accentPurple = Color(red: 137/255, green: 87/255, blue: 229/255) // #8957E5
    private let deepPurpleFill = Color(red: 42/255, green: 21/255, blue: 86/255) // deep purple

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 26) {
                    Text("Identicon")
                        .font(.largeTitle)
                        .bold()

                    IdenticonView(seed: seed, size: pixelSize)
                        .frame(width: previewPointSize, height: previewPointSize)
                        .padding(18)
                        .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                    VStack(spacing: 12) {
                        Text("Seed")
                            .font(.headline)
                        TextField("username / user id", text: $seed)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .textFieldStyle(.roundedBorder)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 360)
                    }

                    VStack(spacing: 12) {
                        Text("Size: \(pixelSize) px")
                            .font(.headline)
                        Slider(value: $size, in: 120...640, step: 10)
                            .frame(maxWidth: 360)
                            .tint(accentPurple)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 44)
                .padding(.bottom, 24)
            }
            .safeAreaInset(edge: .bottom) {
                Button {
                    savePNGAndShare()
                } label: {
                    Text("Download PNG")
                        .frame(maxWidth: 360)
                }
                .buttonStyle(.plain)
                .padding(.vertical, 12)
                .foregroundStyle(.white)
                .background(deepPurpleFill, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(accentPurple, lineWidth: 2)
                )
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(.ultraThinMaterial)
            }
        }
        .sheet(item: $shareItem) { item in
            ShareSheet(activityItems: item.activityItems)
        }
    }

    private func savePNGAndShare() {
        guard let cgImage = IdenticonKit.makeTransparentCGImage(seed: seed, size: pixelSize) else { return }

        let uiImage = UIImage(cgImage: cgImage, scale: 1, orientation: .up)
        guard let pngData = uiImage.pngData() else { return }

        let filename = "identicon_\(pixelSize)px.png"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        do {
            try pngData.write(to: url, options: [.atomic])
            // Sharing a UIImage is more reliable on Simulator; we also include the file URL
            // so "Save to Files" can use the PNG bytes directly.
            shareItem = ShareItem(activityItems: [uiImage, url])
        } catch {
            // If writing fails, do nothing (no user-visible error UI yet).
        }
    }
}

private struct ShareItem: Identifiable {
    let id = UUID()
    let activityItems: [Any]
}

#Preview {
    ContentView()
}

