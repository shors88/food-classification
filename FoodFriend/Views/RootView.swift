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

    @State private var screen: Screen = RootView.initialScreen()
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

    /// For checking screens in the Simulator, which has no camera. Debug builds only.
    /// Launch with:  -demo result <food id>   |   -demo notSure   |   -demoSettings
    private static func initialScreen() -> Screen {
        #if DEBUG
        let args = ProcessInfo.processInfo.arguments
        if let i = args.firstIndex(of: "-demo"), i + 1 < args.count {
            let library = FoodLibrary.loadBundled()
            switch args[i + 1] {
            case "result":
                let id = i + 2 < args.count ? args[i + 2] : "tomato"
                if let food = library.food(id: id) {
                    return .result(food, PretendPhoto.make(emoji: food.emoji))
                }
            case "notSure":
                let guesses = ["peach", "apple"].compactMap(library.food(id:))
                return .notSure(guesses: guesses, PretendPhoto.make(emoji: "🍑"))
            case "notSureEmpty":
                return .notSure(guesses: [], PretendPhoto.make(emoji: "🥄"))
            case "thinking":
                return .thinking(PretendPhoto.make())
            case "camera":
                return .camera
            default:
                break
            }
        }
        #endif
        return .start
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
