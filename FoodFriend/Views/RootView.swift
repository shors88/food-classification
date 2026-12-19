import SwiftUI

/// Decides which screen is showing. The whole app is one simple loop:
/// Start -> Camera -> Thinking -> Result (or Not sure) -> Camera -> ...
struct RootView: View {
    enum Screen: Equatable {
        case start
        case camera
        case thinking(UIImage)
        case result(Food, UIImage)
        case notSure(guesses: [Food], UIImage)
    }

    @State private var screen: Screen = .start
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let library = FoodLibrary.loadBundled()

    var body: some View {
        ZStack {
            switch screen {
            case .start:
                StartView { screen = .camera }

            case .camera:
                CameraScreen { image in
                    screen = .thinking(image)
                }

            case .thinking(let image):
                ThinkingView(image: image)
                    .task { await recognize(image) }

            case .result(let food, let image):
                ResultView(food: food, photo: image) {
                    screen = .camera
                }

            case .notSure(let guesses, let image):
                NotSureView(guesses: guesses, photo: image) { food in
                    screen = .result(food, image)
                } onTryAgain: {
                    screen = .camera
                }
            }
        }
        // No animation when the person has asked iOS to reduce motion.
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: screen)
    }

    private func recognize(_ image: UIImage) async {
        let recognizer = FoodRecognizer(library: library)
        switch await recognizer.recognize(image) {
        case .sure(let food, _):
            screen = .result(food, image)
        case .unsure(let guesses):
            screen = .notSure(guesses: guesses, image)
        }
    }
}

#Preview {
    RootView()
}
