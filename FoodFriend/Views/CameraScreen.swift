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
                    .font(.title3)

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
            Text("What is it?")
                .font(.title2.bold())
                .foregroundStyle(.white)
                .frame(width: 160, height: 160)
                .background(Circle().fill(Theme.primary))
                .overlay(Circle().stroke(.white, lineWidth: 6))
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
            Text("Put the food here")
                .font(.title2.bold())
                .foregroundStyle(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(.black.opacity(0.5), in: Capsule())
            RoundedRectangle(cornerRadius: 40, style: .continuous)
                .stroke(.white, style: StrokeStyle(lineWidth: 6, dash: [24, 16]))
                .frame(width: 280, height: 280)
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
        VStack(spacing: 24) {
            Text(emoji)
                .font(.system(size: 96))
                .accessibilityHidden(true)
            Text(title)
                .font(.title.bold())
                .multilineTextAlignment(.center)
            Text(message)
                .font(.title3)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Button(buttonTitle, action: action)
                .buttonStyle(BigButtonStyle())
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background.ignoresSafeArea())
    }
}

#Preview {
    CameraScreen { _ in }
}
