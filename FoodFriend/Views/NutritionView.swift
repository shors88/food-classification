import SwiftUI

/// Nutrition shown simply: calories, then carbs, protein and fat as picture tiles.
struct NutritionView: View {
    var nutrition: Nutrition
    var serving: String
    @State private var showDetails = false

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                Text("🔥").font(.largeTitle).accessibilityHidden(true)
                Text("\(nutrition.calories) calories")
                    .font(.title.bold())
            }
            .accessibilityElement(children: .combine)

            HStack(spacing: 12) {
                MacroTile(emoji: "⚡️", name: "Carbs", meaning: "give energy",
                          grams: nutrition.carbs, color: .orange)
                MacroTile(emoji: "💪", name: "Protein", meaning: "build muscles",
                          grams: nutrition.protein, color: .blue)
                MacroTile(emoji: "🫒", name: "Fat", meaning: "store energy",
                          grams: nutrition.fat, color: .purple)
            }

            DisclosureGroup("More details", isExpanded: $showDetails) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Serving: \(serving)")
                    Text("Fiber: \(nutrition.fiber.map(Self.grams) ?? "not listed")")
                }
                .font(.body)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 8)
            }
            .font(.headline)
            .tint(.primary)
        }
        .padding(20)
        .background(.white, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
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
        VStack(spacing: 6) {
            Text(emoji).font(.largeTitle).accessibilityHidden(true)
            Text(name).font(.headline)
            Text(NutritionView.grams(grams)).font(.title3.bold())
            Text(meaning)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 140)
        .padding(.vertical, 8)
        .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(name): \(NutritionView.grams(grams)). \(name) \(meaning).")
    }
}
