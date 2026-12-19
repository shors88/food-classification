import SwiftUI

/// Nutrition shown simply: calories, then carbs, protein and fat as colorful tiles.
struct NutritionView: View {
    var nutrition: Nutrition
    var serving: String
    @State private var showDetails = false

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                Text("🔥").font(.system(size: 40)).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 0) {
                    Text("\(nutrition.calories)")
                        .font(.system(size: 44, weight: .heavy, design: .rounded))
                        .foregroundStyle(Theme.ink)
                    Text("calories")
                        .font(Theme.font(.title3, weight: .bold))
                        .foregroundStyle(Theme.inkSoft)
                }
                Spacer()
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(nutrition.calories) calories")

            HStack(spacing: 10) {
                MacroTile(emoji: "⚡️", name: "Carbs", meaning: "give energy",
                          grams: nutrition.carbs, color: Color(red: 0.78, green: 0.29, blue: 0.05))
                MacroTile(emoji: "💪", name: "Protein", meaning: "build muscles",
                          grams: nutrition.protein, color: Theme.blue)
                MacroTile(emoji: "🫒", name: "Fat", meaning: "store energy",
                          grams: nutrition.fat, color: Color(red: 0.49, green: 0.23, blue: 0.80))
            }

            DisclosureGroup(isExpanded: $showDetails) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Serving: \(serving)")
                    Text("Fiber: \(nutrition.fiber.map(Self.grams) ?? "not listed")")
                    Text("Source: USDA FoodData Central")
                }
                .font(Theme.font(.body))
                .foregroundStyle(Theme.inkSoft)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 8)
            } label: {
                Text("More details for grown-ups")
                    .font(Theme.font(.headline, weight: .bold))
                    .foregroundStyle(Theme.ink)
            }
            .tint(Theme.ink)
        }
        .card()
    }

    /// Short version for the small tiles: "<1 g" instead of "less than 1 g".
    static func shortGrams(_ value: Double) -> String {
        value < 1 && value > 0 ? "<1 g" : "\(Int(value.rounded())) g"
    }

    static func grams(_ value: Double) -> String {
        value < 1 && value > 0 ? "less than 1 g" : "\(Int(value.rounded())) g"
    }
}

private struct MacroTile: View {
    var emoji: String
    var name: String
    var meaning: String
    var grams: Double
    var color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(emoji)
                .font(.system(size: 30))
                .frame(width: 52, height: 52)
                .background(.white, in: Circle())
                .accessibilityHidden(true)
            Text(NutritionView.shortGrams(grams))
                .font(Theme.font(.title2, weight: .heavy))
                .foregroundStyle(.white)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
            Text(name)
                .font(Theme.font(.headline, weight: .bold))
                .foregroundStyle(.white)
            Text(meaning)
                .font(Theme.font(.subheadline, weight: .semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 160)
        .padding(.vertical, 10)
        .padding(.horizontal, 4)
        .background(color, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(name): \(NutritionView.grams(grams)). \(name) \(meaning).")
    }
}
