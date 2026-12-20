// Measures how well Food Friend recognizes foods, using a folder of test photos.
//
// Run on a Mac from the project folder:
//   swift tools/evaluate.swift <photos-folder> [--phone]
//
// The photos folder must have one subfolder per food id (for example photos/apple/1.jpg).
// It uses the same rule as the app (FoodRecognizer.swift): Apple's built-in Vision
// classifier looks at the whole photo and at the aiming square, each food keeps its
// best score, then the thresholds decide.
//
// With --phone, each photo is first shrunk into the aiming square on a plain
// table-coloured background, like a real iPhone shot where the food fills only the
// frame. Online photos are framed tightly, so this is the harder, more realistic test.
import CoreGraphics
import Foundation
import ImageIO
import Vision

// The same numbers as FoodRecognizer.swift.
let sureThreshold: Float = 0.4
let clearWinnerThreshold: Float = 0.1
let clearWinnerRatio: Float = 3
let guessThreshold: Float = 0.05
let genericPenalty: Float = 0.1
let aimCenterY: CGFloat = 0.46
let aimSide: CGFloat = 0.55
/// Size of the aiming square in the photo itself (before the margin is added).
let aimFrameSide: CGFloat = 0.45

struct Food: Decodable { let id: String; let visionLabels: [String]; let genericLabels: [String] }

let args = CommandLine.arguments
guard args.count >= 2 else {
    print("Usage: swift tools/evaluate.swift <photos-folder> [--phone]")
    exit(1)
}
let photosURL = URL(fileURLWithPath: args[1])
let phoneMode = args.contains("--phone")

let foods = try JSONDecoder().decode([Food].self,
                                     from: Data(contentsOf: URL(fileURLWithPath: "FoodFriend/foods.json")))
var labelToFood: [String: String] = [:]
var generic = Set<String>()
for f in foods {
    for l in f.visionLabels { labelToFood[l] = f.id }
    for l in f.genericLabels { labelToFood[l] = f.id; generic.insert(l) }
}

/// Loads a photo upright and no larger than 1024 pixels, like the app does.
func loadUpright(_ url: URL) -> CGImage? {
    guard let src = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
    let opts: [CFString: Any] = [
        kCGImageSourceCreateThumbnailFromImageAlways: true,
        kCGImageSourceCreateThumbnailWithTransform: true,
        kCGImageSourceThumbnailMaxPixelSize: 1024,
    ]
    return CGImageSourceCreateThumbnailAtIndex(src, 0, opts as CFDictionary)
}

/// Puts the photo inside the aiming square of a 3:4 "iPhone photo" with a plain background.
func phoneShot(_ img: CGImage, background: Int) -> CGImage {
    let w = 768, h = 1024
    let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0,
                        space: CGColorSpaceCreateDeviceRGB(),
                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let colors: [(CGFloat, CGFloat, CGFloat)] = [
        (0.55, 0.38, 0.24), (0.75, 0.75, 0.73), (0.93, 0.92, 0.90), (0.22, 0.20, 0.19),
    ]
    let c = colors[background % colors.count]
    ctx.setFillColor(red: c.0, green: c.1, blue: c.2, alpha: 1)
    ctx.fill(CGRect(x: 0, y: 0, width: w, height: h))
    for i in stride(from: 0, to: h, by: 37) {
        ctx.setFillColor(red: c.0 * 0.93, green: c.1 * 0.93, blue: c.2 * 0.93, alpha: 1)
        ctx.fill(CGRect(x: 0, y: i, width: w, height: 9 + (i % 5)))
    }
    let box = aimFrameSide * CGFloat(w)
    let s = min(box / CGFloat(img.width), box / CGFloat(img.height))
    let dw = CGFloat(img.width) * s, dh = CGFloat(img.height) * s
    let cy = CGFloat(h) * (1 - aimCenterY)
    ctx.draw(img, in: CGRect(x: (CGFloat(w) - dw) / 2, y: cy - dh / 2, width: dw, height: dh))
    return ctx.makeImage()!
}

func aimingSquare(_ img: CGImage) -> CGImage {
    let w = CGFloat(img.width), h = CGFloat(img.height)
    let side = min(aimSide * w, h)
    var r = CGRect(x: (w - side) / 2, y: h * aimCenterY - side / 2, width: side, height: side)
    r.origin.y = max(0, min(h - side, r.origin.y))
    return img.cropping(to: r.integral) ?? img
}

func classify(_ img: CGImage) -> [VNClassificationObservation] {
    let request = VNClassifyImageRequest()
    let handler = VNImageRequestHandler(cgImage: img)
    guard (try? handler.perform([request])) != nil else { return [] }
    return request.results ?? []
}

var total = 0, correct = 0, wrong = 0, unsure = 0, guessedRight = 0
var perFood: [String: (n: Int, ok: Int)] = [:]
var mistakes: [String] = []

let fm = FileManager.default
for folder in try fm.contentsOfDirectory(atPath: photosURL.path).sorted() {
    let dir = photosURL.appendingPathComponent(folder)
    var isDir: ObjCBool = false
    guard fm.fileExists(atPath: dir.path, isDirectory: &isDir), isDir.boolValue else { continue }
    for (i, file) in try fm.contentsOfDirectory(atPath: dir.path).sorted().enumerated()
    where ["jpg", "jpeg", "png", "heic"].contains((file as NSString).pathExtension.lowercased()) {
        guard var img = loadUpright(dir.appendingPathComponent(file)) else { continue }
        if phoneMode {
            img = phoneShot(img, background: folder.unicodeScalars.reduce(0) { $0 + Int($1.value) } + i)
        }

        // Same decision rule as FoodRecognizer.decide in the app.
        var best: [String: Float] = [:]
        for look in [img, aimingSquare(img)] {
            for obs in classify(look) {
                guard let id = labelToFood[obs.identifier] else { continue }
                let score = obs.confidence - (generic.contains(obs.identifier) ? genericPenalty : 0)
                best[id] = max(best[id] ?? -1, score)
            }
        }
        let matches = best.sorted { $0.value > $1.value }
        total += 1
        var entry = perFood[folder] ?? (0, 0)
        entry.n += 1
        var named: (String, Float)?
        if let top = matches.first {
            let runnerUp = matches.count > 1 ? matches[1].value : 0
            if top.value >= sureThreshold
                || (top.value >= clearWinnerThreshold && top.value >= clearWinnerRatio * max(runnerUp, 0.001)) {
                named = (top.key, top.value)
            }
        }
        if let named {
            if named.0 == folder { correct += 1; entry.ok += 1 }
            else { wrong += 1; mistakes.append("\(folder)/\(file) -> \(named.0) (\(String(format: "%.2f", named.1)))") }
        } else {
            unsure += 1
            let guesses = matches.filter { $0.value >= guessThreshold }.prefix(2).map(\.key)
            if guesses.contains(folder) { guessedRight += 1 }
        }
        perFood[folder] = entry
    }
}

func pct(_ a: Int) -> String { total == 0 ? "0%" : String(format: "%.0f%%", Double(a) / Double(total) * 100) }
print("\(phoneMode ? "Phone-style" : "Original") photos: \(total)")
print("Named correctly: \(correct) (\(pct(correct)))")
print("Named wrongly:   \(wrong) (\(pct(wrong)))")
print("Not sure:        \(unsure) (\(pct(unsure))); right food among its guesses: \(guessedRight)")
print("\nPer food (correct / photos):")
for (id, e) in perFood.sorted(by: { $0.key < $1.key }) { print("  \(id): \(e.ok)/\(e.n)") }
if !mistakes.isEmpty { print("\nWrong answers:"); mistakes.forEach { print("  " + $0) } }
