import SwiftUI

/// The result card: what the food is, a fun fact, and its nutrition. Read out loud.
/// The colors follow the food's kind: red for fruit, green for vegetables, and so on.
struct ResultView: View {
    var food: Food
    var photo: UIImage
    var onFindAnother: () -> Void

    @AppStorage("voiceOn") private var voiceOn = true
    @AppStorage("showNutrition") private var showNutrition = true

    private var color: Color { food.category.color }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                header

                // What it is
                VStack(spacing: 12) {
                    Text(food.explanation)
                        .font(Theme.font(.title2, weight: .medium))
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .card()

                // Fun fact
                HStack(alignment: .top, spacing: 14) {
                    Text("⭐️")
                        .font(.system(size: 36))
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Fun fact!")
                            .font(Theme.font(.headline, weight: .heavy))
                            .foregroundStyle(Theme.ink)
                        Text(food.funFact)
                            .font(Theme.font(.title3, weight: .medium))
                            .foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }
                .padding(20)
                .background(Color(red: 1.0, green: 0.95, blue: 0.75), in: RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous))
                .accessibilityElement(children: .combine)

                if showNutrition {
                    NutritionView(nutrition: food.nutrition, serving: food.serving)
                }

                Button(action: say) {
                    Label("Hear it again", systemImage: "speaker.wave.2.fill")
                }
                .buttonStyle(BigButtonStyle(color: Theme.blue))

                Button(action: onFindAnother) {
                    Label("Find another food", systemImage: "camera.fill")
                }
                .buttonStyle(BigButtonStyle(color: Theme.orange))
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .statusBarBackground()
        .background(food.category.tint.ignoresSafeArea())
        .background(Color.white.ignoresSafeArea())
        .onAppear { if voiceOn { say() } }
        .onDisappear { Speaker.shared.stop() }
        .sensoryFeedback(.success, trigger: food.id)
    }

    /// A big colored banner with the photo, the emoji and the food's name.
    private var header: some View {
        VStack(spacing: 14) {
            ZStack(alignment: .bottomTrailing) {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 200, height: 200)
                    .clipShape(Circle())
                    .overlay(Circle().strokeBorder(.white, lineWidth: 6))
                Text(food.emoji)
                    .font(.system(size: 56))
                    .padding(10)
                    .background(.white, in: Circle())
                    .offset(x: 12, y: 8)
            }
            .accessibilityHidden(true)

            Text(food.category.label.uppercased())
                .font(Theme.font(.subheadline, weight: .heavy))
                .tracking(2)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundStyle(color)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(.white, in: Capsule())

            Text(food.callout)
                .font(Theme.font(.largeTitle, weight: .heavy))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
        }
        .padding(.vertical, 28)
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity)
        .background(color, in: RoundedRectangle(cornerRadius: 36, style: .continuous))
        .shadow(color: color.opacity(0.35), radius: 14, y: 8)
        .padding(.top, 8)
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
        id: "tomato", name: "Tomato", callout: "This is a tomato!", emoji: "🍅", category: .vegetable,
        explanation: "Tomatoes grow on vines and are full of juice. We eat them like a vegetable.",
        funFact: "Tomatoes are really a fruit, because they have seeds inside.",
        serving: "1 medium tomato (123 g)",
        nutrition: Nutrition(calories: 22, carbs: 4.8, protein: 1.1, fat: 0.2, fiber: 1.5),
        visionLabels: ["tomato"], genericLabels: [], source: "USDA FoodData Central, FDC ID 170457")
}
