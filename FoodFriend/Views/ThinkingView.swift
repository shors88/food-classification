import SwiftUI

/// Shown for the second or so while the app looks at the photo.
struct ThinkingView: View {
    var image: UIImage

    var body: some View {
        VStack(spacing: 32) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 240, height: 240)
                .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
                .accessibilityHidden(true)
            ProgressView()
                .controlSize(.large)
            Text("Let me look…")
                .font(.largeTitle.bold())
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background.ignoresSafeArea())
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    ThinkingView(image: PretendPhoto.make())
}
