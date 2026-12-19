import SwiftUI

/// Nutrition shown simply: calories, then carbs, protein and fat as colorful tiles.
struct NutritionView: View {
    var nutrition: Nutrition
    var serving: String
    @State private var showDetails = false
    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                Text("🔥").font(.system(size: 40)).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 0) {
                    Text("\(nutrition.calories)")
                        .font(Theme.font(.largeTitle, weight: .heavy))
                        .foregroundStyle(Theme.ink)
                    Text("calories")
                        .font(Theme.font(.title3, weight: .bold))
                        .foregroundStyle(Theme.inkSoft)
                }
                Spacer()
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(nutrition.calories) calories")

            // Side by side normally; stacked when the person uses very large text.
            let stacked = textSize.isAccessibilitySize
            let tileLayout = stacked
                ? AnyLayout(VStackLayout(spacing: 10))
                : AnyLayout(HStackLayout(spacing: 10))
            tileLayout {
                MacroTile(emoji: "⚡️", name: "Carbs", meaning: "give energy",
                          grams: nutrition.carbs, color: Color(red: 0.78, green: 0.29, blue: 0.05), stacked: stacked)
                MacroTile(emoji: "💪", name: "Protein", meaning: "builds muscles",
                          grams: nutrition.protein, color: Theme.blue, stacked: stacked)
                MacroTile(emoji: "🫒", name: "Fat", meaning: "stores energy",
                          grams: nutrition.fat, color: Color(red: 0.49, green: 0.23, blue: 0.80), stacked: stacked)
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

    /// Short version for the tiles: one decimal under 1 g ("0.3 g"), whole grams otherwise ("12 g").
    static func shortGrams(_ value: Double) -> String {
        value < 1 && value > 0 ? String(format: "%.1f g", value) : "\(Int(value.rounded())) g"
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
    /// True when the tiles sit on top of each other (very large text).
    var stacked = false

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
                .lineLimit(1)
                .fixedSize()
            Text(name)
                .font(Theme.font(.headline, weight: .bold))
                .foregroundStyle(.white)
            Text(meaning)
                .font(Theme.font(.subheadline, weight: .semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                // Side by side, every tile saves room for 2 lines so the tiles line up.
                // Stacked, there is nothing to line up with, so no empty line is kept.
                .lineLimit(2, reservesSpace: !stacked)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, minHeight: stacked ? nil : 160, alignment: .top)
        .padding(.vertical, 10)
        .padding(.horizontal, 4)
        .background(color, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(name): \(NutritionView.shortGrams(grams)). \(name) \(meaning).")
    }
}
