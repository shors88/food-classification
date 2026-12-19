import SwiftUI

/// Shows the photo the child just took.
/// In a later phase this becomes the result card with the food's name and facts.
struct SnapshotView: View {
    var image: UIImage?
    var onTryAgain: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, maxHeight: 360)
                    .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
                    .accessibilityLabel("The photo you took")
            }

            Text("Great photo!")
                .font(.largeTitle.bold())

            Text("Soon I'll be able to tell you what this food is.")
                .font(.title2)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            Spacer()

            Button("Find another food", action: onTryAgain)
                .buttonStyle(BigButtonStyle())
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background.ignoresSafeArea())
    }
}

#Preview {
    SnapshotView(image: PretendPhoto.make()) {}
}
