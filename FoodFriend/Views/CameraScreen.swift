import SwiftUI

/// The camera screen: a live view, a frame to aim at, and one big button.
struct CameraScreen: View {
    var onCapture: (UIImage) -> Void

    @State private var camera = CameraModel()
    @State private var isCapturing = false
    @Environment(\.openURL) private var openURL

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            switch camera.status {
            case .starting:
                ProgressView("Getting the camera ready…")
                    .tint(.white)
                    .foregroundStyle(.white)
                    .font(Theme.font(.title3, weight: .semibold))

            case .running:
                CameraPreview(session: camera.session)
                    .ignoresSafeArea()
                    .accessibilityLabel("Camera view")
                    .accessibilityHint("Point the camera at a food, then tap What is it")
                AimingFrame()
                VStack {
                    Spacer()
                    captureButton
                }
                .padding(.bottom, 40)

            case .denied:
                MessageView(
                    emoji: "📷",
                    title: "I need the camera to see food",
                    message: "Ask a grown-up to turn on the camera for Food Friend in Settings.",
                    buttonTitle: "Open Settings"
                ) {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        openURL(url)
                    }
                }

            case .unavailable:
                MessageView(
                    emoji: "🙈",
                    title: "I can't find a camera",
                    message: "This device has no camera. You can try with a pretend photo instead.",
                    buttonTitle: "Use a pretend photo"
                ) {
                    onCapture(PretendPhoto.make())
                }
            }
        }
        .task { await camera.start() }
        .onDisappear { camera.stop() }
    }

    private var captureButton: some View {
        Button {
            Task {
                isCapturing = true
                if let image = await camera.capturePhoto() {
                    onCapture(image)
                }
                isCapturing = false
            }
        } label: {
            VStack(spacing: 6) {
                Image(systemName: "sparkle.magnifyingglass")
                    .font(.system(size: 40, weight: .bold))
                Text("What is it?")
                    .font(Theme.font(.title3, weight: .heavy))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            .foregroundStyle(.white)
            .frame(width: 170, height: 170)
            .background(Circle().fill(Theme.orange))
            .overlay(Circle().strokeBorder(.white, lineWidth: 8))
            .shadow(color: .black.opacity(0.35), radius: 12, y: 6)
        }
        .disabled(isCapturing)
        .sensoryFeedback(.impact, trigger: isCapturing) { _, new in new }
        .accessibilityLabel("What is it?")
        .accessibilityHint("Takes a photo of the food")
    }
}

/// A soft rounded frame that shows the child where to put the food.
private struct AimingFrame: View {
    var body: some View {
        VStack(spacing: 16) {
            Label("Put the food here", systemImage: "hand.point.down.fill")
                .font(Theme.font(.title2, weight: .heavy))
                .foregroundStyle(.white)
                .padding(.horizontal, 22)
                .padding(.vertical, 12)
                .background(Theme.ink.opacity(0.85), in: Capsule())
            RoundedRectangle(cornerRadius: 44, style: .continuous)
                .stroke(.white, style: StrokeStyle(lineWidth: 7, lineCap: .round, dash: [28, 18]))
                .frame(width: 290, height: 290)
                .shadow(color: .black.opacity(0.4), radius: 6)
        }
        .padding(.bottom, 160)
        .accessibilityHidden(true)
    }
}

/// A friendly full-screen message with one button.
private struct MessageView: View {
    var emoji: String
    var title: String
    var message: String
    var buttonTitle: String
    var action: () -> Void

    var body: some View {
        FitOrScroll {
        VStack(spacing: 24) {
            Text(emoji)
                .font(.system(size: 96))
                .accessibilityHidden(true)
            Text(title)
                .font(Theme.font(.largeTitle, weight: .heavy))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Text(message)
                .font(Theme.font(.title3, weight: .semibold))
                .foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Button(buttonTitle, action: action)
                .buttonStyle(BigButtonStyle(color: Theme.orange))
        }
        .padding(32)
        }
        .background(Theme.skyGradient.ignoresSafeArea())
    }
}

#Preview {
    CameraScreen { _ in }
}
