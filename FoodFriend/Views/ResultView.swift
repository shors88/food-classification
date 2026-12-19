import SwiftUI

/// The result card: what the food is, a fun fact, and its nutrition. Read out loud.
struct ResultView: View {
    var food: Food
    var photo: UIImage
    var onFindAnother: () -> Void

    @AppStorage("voiceOn") private var voiceOn = true
    @AppStorage("showNutrition") private var showNutrition = true

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                ZStack(alignment: .bottomTrailing) {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 260)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
                    Text(food.emoji)
                        .font(.system(size: 72))
                        .padding(8)
                }
                .accessibilityHidden(true)

                Text(food.callout)
                    .font(.largeTitle.bold())
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)

                Text(food.explanation)
                    .font(.title2)
                    .multilineTextAlignment(.center)

                Label {
                    Text(food.funFact).font(.title3)
                } icon: {
                    Text("⭐️").accessibilityHidden(true)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.yellow.opacity(0.18), in: RoundedRectangle(cornerRadius: 20, style: .continuous))

                if showNutrition {
                    NutritionView(nutrition: food.nutrition, serving: food.serving)
                }

                Button {
                    say()
                } label: {
                    Label("Hear it again", systemImage: "speaker.wave.2.fill")
                }
                .buttonStyle(BigButtonStyle(color: .blue))

                Button("Find another food", action: onFindAnother)
                    .buttonStyle(BigButtonStyle())
            }
            .padding(24)
        }
        .background(Theme.background.ignoresSafeArea())
        .onAppear { if voiceOn { say() } }
        .onDisappear { Speaker.shared.stop() }
        .sensoryFeedback(.success, trigger: food.id)
    }

    private var spokenText: String {
        "\(food.callout) \(food.explanation) Fun fact: \(food.funFact)"
    }

    private func say() {
        if UIAccessibility.isVoiceOverRunning {
            // VoiceOver already talks; announce through it so voices don't overlap.
            UIAccessibility.post(notification: .announcement, argument: spokenText)
        } else {
            Speaker.shared.speak(spokenText)
        }
    }
}

#Preview {
    ResultView(food: .preview, photo: PretendPhoto.make()) {}
}

extension Food {
    static let preview = Food(
        id: "tomato", name: "Tomato", callout: "This is a tomato!", emoji: "🍅", category: .fruit,
        explanation: "Tomatoes grow on vines and are full of juice.",
        funFact: "Tomatoes are really a fruit, not a vegetable!",
        serving: "1 medium tomato (123 g)",
        nutrition: Nutrition(calories: 22, carbs: 4.8, protein: 1.1, fat: 0.2, fiber: 1.5),
        visionLabels: ["tomato"], genericLabels: [], source: "USDA FoodData Central, FDC ID 170457")
}
