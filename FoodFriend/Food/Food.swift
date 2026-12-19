import Foundation

/// One food the app knows about. All foods live in `foods.json`.
struct Food: Codable, Identifiable, Hashable {
    enum Category: String, Codable {
        case fruit, vegetable, grain, dairy, protein, snack, drink
    }

    /// Short unique name used in code, like "tomato".
    let id: String
    /// Name shown and spoken to the child, like "Tomato".
    let name: String
    /// The sentence that introduces the food, like "This is a tomato!" or "These are grapes!"
    let callout: String
    let emoji: String
    let category: Category
    /// One or two short sentences at about a first-grade reading level.
    let explanation: String
    let funFact: String
    /// What the nutrition numbers are for, like "1 medium tomato (123 g)".
    let serving: String
    let nutrition: Nutrition
    /// Labels from Apple's built-in Vision classifier that mean this food.
    let visionLabels: [String]
    /// Broader Vision labels, like "melon" for cantaloupe, that only count
    /// when no more specific label scores about as high.
    let genericLabels: [String]
    /// Where the nutrition numbers came from, so every number can be checked.
    let source: String
}

/// Nutrition for one typical serving.
struct Nutrition: Codable, Hashable {
    let calories: Int
    let carbs: Double    // grams
    let protein: Double  // grams
    let fat: Double      // grams
    let fiber: Double?   // grams; nil when USDA has no value
}
