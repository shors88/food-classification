import Foundation

/// Loads every food from `foods.json` and finds foods by name or Vision label.
struct FoodLibrary {
    let foods: [Food]
    private let byVisionLabel: [String: Food]

    init(foods: [Food]) {
        self.foods = foods
        var map: [String: Food] = [:]
        for food in foods {
            for label in food.visionLabels {
                map[label] = food
            }
        }
        byVisionLabel = map
    }

    /// Reads `foods.json` from inside the app.
    static func loadBundled() -> FoodLibrary {
        guard let url = Bundle.main.url(forResource: "foods", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let foods = try? JSONDecoder().decode([Food].self, from: data) else {
            assertionFailure("foods.json is missing or has a mistake in it")
            return FoodLibrary(foods: [])
        }
        return FoodLibrary(foods: foods)
    }

    func food(forVisionLabel label: String) -> Food? {
        byVisionLabel[label]
    }

    func food(id: String) -> Food? {
        foods.first { $0.id == id }
    }
}
