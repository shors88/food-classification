import UIKit
import Vision

/// What the app decided after looking at a photo.
enum RecognitionResult: Equatable {
    /// Confident enough to name the food.
    case sure(Food, confidence: Float)
    /// Not confident: here are the best guesses (may be empty).
    case unsure(guesses: [Food])
}

/// Looks at a photo and works out which food it shows,
/// using the image classifier that comes built into iOS.
struct FoodRecognizer {
    let library: FoodLibrary
    /// How confident Vision must be before the app names a food (0 to 1).
    var sureThreshold: Float = 0.3
    /// Lowest confidence for a food to be offered as a guess.
    var guessThreshold: Float = 0.05
    /// Vision gives a broad label (like "melon") the same score as the specific one
    /// (like "watermelon"). Broad labels lose this much so the specific one wins ties.
    var genericPenalty: Float = 0.1

    func recognize(_ image: UIImage) async -> RecognitionResult {
        let observations = await Self.classify(image)
        return decide(from: observations.map { ($0.identifier, $0.confidence) })
    }

    /// The decision rule, kept separate from Vision so it can be tested.
    func decide(from labels: [(identifier: String, confidence: Float)]) -> RecognitionResult {
        // Keep only labels that mean one of our foods, best first, one entry per food.
        let scored = labels.compactMap { label -> (food: Food, confidence: Float)? in
            guard let food = library.food(forVisionLabel: label.identifier) else { return nil }
            let penalty = library.isGeneric(label.identifier) ? genericPenalty : 0
            return (food, label.confidence - penalty)
        }
        var seen = Set<String>()
        var matches: [(food: Food, confidence: Float)] = []
        for match in scored.sorted(by: { $0.confidence > $1.confidence }) where !seen.contains(match.food.id) {
            seen.insert(match.food.id)
            matches.append(match)
        }

        if let best = matches.first, best.confidence >= sureThreshold {
            return .sure(best.food, confidence: best.confidence)
        }
        let guesses = matches
            .filter { $0.confidence >= guessThreshold }
            .prefix(2)
            .map(\.food)
        return .unsure(guesses: Array(guesses))
    }

    /// Runs Apple's built-in classifier. It knows about 1,300 kinds of things.
    private static func classify(_ image: UIImage) async -> [VNClassificationObservation] {
        guard let cgImage = image.cgImage else { return [] }
        let orientation = CGImagePropertyOrientation(image.imageOrientation)
        return await Task.detached(priority: .userInitiated) {
            let request = VNClassifyImageRequest()
            let handler = VNImageRequestHandler(cgImage: cgImage, orientation: orientation)
            do {
                try handler.perform([request])
                return request.results ?? []
            } catch {
                return []
            }
        }.value
    }
}

extension CGImagePropertyOrientation {
    /// Photos remember which way up the phone was held; Vision needs to know too.
    init(_ orientation: UIImage.Orientation) {
        switch orientation {
        case .up: self = .up
        case .down: self = .down
        case .left: self = .left
        case .right: self = .right
        case .upMirrored: self = .upMirrored
        case .downMirrored: self = .downMirrored
        case .leftMirrored: self = .leftMirrored
        case .rightMirrored: self = .rightMirrored
        @unknown default: self = .up
        }
    }
}
