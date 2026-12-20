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
///
/// It looks twice: once at the whole photo, and once at just the aiming square
/// the child was told to put the food in. A real photo has lots of table and
/// background around the food, which makes Vision unsure; the close-up fixes that.
/// Each food keeps its best score from the two looks (chapter 9 explains how this
/// was tested).
struct FoodRecognizer {
    let library: FoodLibrary
    /// A food this confident is named straight away (0 to 1).
    var sureThreshold: Float = 0.4
    /// A food can also be named with a lower score, if it is at least this confident...
    var clearWinnerThreshold: Float = 0.1
    /// ...and scores at least this many times more than the next food.
    var clearWinnerRatio: Float = 3
    /// Lowest confidence for a food to be offered as a guess.
    var guessThreshold: Float = 0.05
    /// Vision gives a broad label (like "melon") the same score as the specific one
    /// (like "watermelon"). Broad labels lose this much so the specific one wins ties.
    var genericPenalty: Float = 0.1

    /// Where the aiming square on the camera screen lands in the photo:
    /// centred across, 46% of the way down, and (with a little margin) 55% of the photo's width.
    static let aimCenterY: CGFloat = 0.46
    static let aimSide: CGFloat = 0.55

    func recognize(_ image: UIImage) async -> RecognitionResult {
        guard let upright = Self.uprightImage(image) else { return .unsure(guesses: []) }
        let looks = [upright, Self.aimingSquare(of: upright)]
        var labelSets: [[(identifier: String, confidence: Float)]] = []
        for look in looks {
            let observations = await Self.classify(look)
            labelSets.append(observations.map { ($0.identifier, $0.confidence) })
        }
        return decide(from: labelSets)
    }

    /// The decision rule, kept separate from Vision so it can be tested.
    /// `labelSets` holds Vision's labels for each look at the photo.
    func decide(from labelSets: [[(identifier: String, confidence: Float)]]) -> RecognitionResult {
        // Each food's best score across all looks and all of its labels.
        var best: [String: (food: Food, confidence: Float)] = [:]
        for labels in labelSets {
            for label in labels {
                guard let food = library.food(forVisionLabel: label.identifier) else { continue }
                let penalty = library.isGeneric(label.identifier) ? genericPenalty : 0
                let score = label.confidence - penalty
                if score > (best[food.id]?.confidence ?? -1) {
                    best[food.id] = (food, score)
                }
            }
        }
        let matches = best.values.sorted { $0.confidence > $1.confidence }

        if let top = matches.first {
            let runnerUp = matches.count > 1 ? matches[1].confidence : 0
            let isClearWinner = top.confidence >= clearWinnerThreshold
                && top.confidence >= clearWinnerRatio * max(runnerUp, 0.001)
            if top.confidence >= sureThreshold || isClearWinner {
                return .sure(top.food, confidence: top.confidence)
            }
        }
        let guesses = matches
            .filter { $0.confidence >= guessThreshold }
            .prefix(2)
            .map(\.food)
        return .unsure(guesses: Array(guesses))
    }

    /// Turns the photo the right way up and shrinks it to at most 1024 pixels,
    /// so the crop below lands where the child aimed. (Vision works at a small size anyway.)
    private static func uprightImage(_ image: UIImage, maxSide: CGFloat = 1024) -> CGImage? {
        let scale = min(1, maxSide / max(image.size.width, image.size.height))
        let size = CGSize(width: (image.size.width * scale).rounded(),
                          height: (image.size.height * scale).rounded())
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }.cgImage
    }

    /// Cuts out the square around the aiming frame.
    private static func aimingSquare(of image: CGImage) -> CGImage {
        let w = CGFloat(image.width), h = CGFloat(image.height)
        let side = min(aimSide * w, h)
        var rect = CGRect(x: (w - side) / 2, y: h * aimCenterY - side / 2, width: side, height: side)
        rect.origin.y = max(0, min(h - side, rect.origin.y))
        return image.cropping(to: rect.integral) ?? image
    }

    /// Runs Apple's built-in classifier. It knows about 1,300 kinds of things.
    private static func classify(_ cgImage: CGImage) async -> [VNClassificationObservation] {
        await Task.detached(priority: .userInitiated) {
            let request = VNClassifyImageRequest()
            let handler = VNImageRequestHandler(cgImage: cgImage)
            do {
                try handler.perform([request])
                return request.results ?? []
            } catch {
                return []
            }
        }.value
    }
}
