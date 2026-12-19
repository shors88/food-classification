import SwiftUI

/// Decides which screen is showing. The whole app is one simple loop:
/// Start -> Camera -> Snapshot -> Camera -> ...
struct RootView: View {
    enum Screen: Equatable {
        case start
        case camera
        case snapshot
    }

    @State private var screen: Screen = .start
    @State private var snapshot: UIImage?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            switch screen {
            case .start:
                StartView {
                    screen = .camera
                }
            case .camera:
                CameraScreen { image in
                    snapshot = image
                    screen = .snapshot
                }
            case .snapshot:
                SnapshotView(image: snapshot) {
                    screen = .camera
                }
            }
        }
        // No animation when the person has asked iOS to reduce motion.
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: screen)
    }
}

#Preview {
    RootView()
}
