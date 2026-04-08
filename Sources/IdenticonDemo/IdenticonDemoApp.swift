import SwiftUI
import IdenticonKit

@main
struct IdenticonDemoApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

private struct ContentView: View {
    @State private var seed: String = "220007636"
    @State private var size: Double = 420

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("GitHub-styled Identicon")
                .font(.title2)
                .bold()

            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Seed")
                        .font(.headline)
                    TextField("username / user id", text: $seed)
                        .textFieldStyle(.roundedBorder)

                    HStack {
                        Text("Size: \(Int(size))")
                            .font(.headline)
                        Slider(value: $size, in: 120...640, step: 10)
                            .frame(maxWidth: 220)
                    }
                }

                Spacer(minLength: 12)

                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color(.sRGB, white: 0.96, opacity: 1))
                    IdenticonView(seed: seed, size: Int(size.rounded()))
                            .padding(16)
                }
                .frame(width: 320, height: 320)
            }

            Divider()

            Text("Tip: same seed always gives the same image.")
                .foregroundStyle(.secondary)
        }
        .padding(20)
        .frame(minWidth: 720, minHeight: 420)
    }
}

