// Measures how well Food Friend recognizes foods, using a folder of test photos.
//
// Run on a Mac from the project folder:
//   swift tools/evaluate.swift <photos-folder> [sure-threshold]
//
// The photos folder must have one subfolder per food id (for example photos/apple/1.jpg).
// It uses the same rule as the app: Apple's built-in Vision classifier, then the
// Vision labels listed in FoodFriend/foods.json, then a confidence threshold.
import Foundation
import Vision

struct Food: Decodable { let id: String; let visionLabels: [String] }

let args = CommandLine.arguments
guard args.count >= 2 else {
    print("Usage: swift tools/evaluate.swift <photos-folder> [sure-threshold]")
    exit(1)
}
let photosURL = URL(fileURLWithPath: args[1])
let sureThreshold = Float(args.count >= 3 ? args[2] : "0.3") ?? 0.3
let guessThreshold: Float = 0.05

let foods = try JSONDecoder().decode([Food].self,
                                     from: Data(contentsOf: URL(fileURLWithPath: "FoodFriend/foods.json")))
var labelToFood: [String: String] = [:]
for f in foods { for l in f.visionLabels { labelToFood[l] = f.id } }

var total = 0, correct = 0, wrong = 0, unsure = 0, guessedRight = 0
var perFood: [String: (n: Int, ok: Int)] = [:]
var mistakes: [String] = []

let fm = FileManager.default
for folder in try fm.contentsOfDirectory(atPath: photosURL.path).sorted() {
    let dir = photosURL.appendingPathComponent(folder)
    var isDir: ObjCBool = false
    guard fm.fileExists(atPath: dir.path, isDirectory: &isDir), isDir.boolValue else { continue }
    for file in try fm.contentsOfDirectory(atPath: dir.path).sorted()
    where ["jpg", "jpeg", "png", "heic"].contains((file as NSString).pathExtension.lowercased()) {
        let url = dir.appendingPathComponent(file)
        let request = VNClassifyImageRequest()
        let handler = VNImageRequestHandler(url: url)
        guard (try? handler.perform([request])) != nil, let results = request.results else { continue }

        // Same decision rule as FoodRecognizer.decide in the app.
        var seen = Set<String>()
        var matches: [(String, Float)] = []
        for obs in results.sorted(by: { $0.confidence > $1.confidence }) {
            guard let id = labelToFood[obs.identifier], !seen.contains(id) else { continue }
            seen.insert(id); matches.append((id, obs.confidence))
        }
        total += 1
        var entry = perFood[folder] ?? (0, 0)
        entry.n += 1
        if let best = matches.first, best.1 >= sureThreshold {
            if best.0 == folder { correct += 1; entry.ok += 1 }
            else { wrong += 1; mistakes.append("\(folder)/\(file) -> \(best.0) (\(String(format: "%.2f", best.1)))") }
        } else {
            unsure += 1
            let guesses = matches.filter { $0.1 >= guessThreshold }.prefix(2).map(\.0)
            if guesses.contains(folder) { guessedRight += 1 }
        }
        perFood[folder] = entry
    }
}

func pct(_ a: Int) -> String { total == 0 ? "0%" : String(format: "%.0f%%", Double(a) / Double(total) * 100) }
print("Threshold \(sureThreshold), \(total) photos")
print("Named correctly: \(correct) (\(pct(correct)))")
print("Named wrongly:   \(wrong) (\(pct(wrong)))")
print("Not sure:        \(unsure) (\(pct(unsure))); right food among its guesses: \(guessedRight)")
print("\nPer food (correct / photos):")
for (id, e) in perFood.sorted(by: { $0.key < $1.key }) { print("  \(id): \(e.ok)/\(e.n)") }
if !mistakes.isEmpty { print("\nWrong answers:"); mistakes.forEach { print("  " + $0) } }
