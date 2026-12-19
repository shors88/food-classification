import SwiftUI

/// Shown for the second or so while the app looks at the photo.
struct ThinkingView: View {
    var image: UIImage

    var body: some View {
        ZStack {
            Theme.skyGradient.ignoresSafeArea()
            VStack(spacing: 28) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 240, height: 240)
                    .clipShape(Circle())
                    .overlay(Circle().strokeBorder(.white, lineWidth: 8))
                    .shadow(color: .black.opacity(0.15), radius: 16, y: 8)
                    .accessibilityHidden(true)
                ProgressView()
                    .controlSize(.large)
                    .tint(Theme.teal)
                Text("Let me look…")
                    .font(.system(size: 40, weight: .heavy, design: .rounded))
                    .foregroundStyle(Theme.ink)
            }
            .padding(32)
            .accessibilityElement(children: .combine)
        }
    }
}

#Preview {
    ThinkingView(image: PretendPhoto.make())
}
