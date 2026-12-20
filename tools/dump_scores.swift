// Saves Apple Vision's raw scores for every test photo, so the decision rule can be
// tuned without re-running Vision each time.
//
// Run on a Mac from the project folder:
//   swift tools/dump_scores.swift <photos-folder> <output.jsonl>
//
// For each photo it scores three "sources":
//   orig  - the photo as it is (online photos are usually tightly framed)
//   phone - the photo shrunk into the app's aiming square on a plain table-like
//           background, like a real iPhone shot where the food fills only the frame
//   dim   - the phone version, darker (indoor light)
// and three "crops" of each: full image, the aiming square, and a looser middle square.
import CoreGraphics
import Foundation
import ImageIO
import Vision

let args = CommandLine.arguments
guard args.count >= 3 else {
    print("Usage: swift tools/dump_scores.swift <photos-folder> <output.jsonl>")
    exit(1)
}
let photosURL = URL(fileURLWithPath: args[1])
let outURL = URL(fileURLWithPath: args[2])

/// Loads a photo upright and no larger than `maxSide` pixels.
func loadUpright(_ url: URL, maxSide: Int = 1024) -> CGImage? {
    guard let src = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
    let opts: [CFString: Any] = [
        kCGImageSourceCreateThumbnailFromImageAlways: true,
        kCGImageSourceCreateThumbnailWithTransform: true,
        kCGImageSourceThumbnailMaxPixelSize: maxSide,
    ]
    return CGImageSourceCreateThumbnailAtIndex(src, 0, opts as CFDictionary)
}

func context(_ w: Int, _ h: Int) -> CGContext {
    CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0,
              space: CGColorSpaceCreateDeviceRGB(),
              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
}

/// Same geometry as the app: the aiming square is 45% of the photo's width,
/// centred across and 46% of the way down.
let aimCenterY: CGFloat = 0.46
let aimSide: CGFloat = 0.45

func phoneShot(_ img: CGImage, background: Int, dim: Bool) -> CGImage {
    let w = 768, h = 1024
    let ctx = context(w, h)
    let colors: [(CGFloat, CGFloat, CGFloat)] = [
        (0.55, 0.38, 0.24), (0.75, 0.75, 0.73), (0.93, 0.92, 0.90), (0.22, 0.20, 0.19),
    ]
    let c = colors[background % colors.count]
    ctx.setFillColor(red: c.0, green: c.1, blue: c.2, alpha: 1)
    ctx.fill(CGRect(x: 0, y: 0, width: w, height: h))
    // a few soft stripes so the table isn't perfectly flat
    for i in stride(from: 0, to: h, by: 37) {
        ctx.setFillColor(red: c.0 * 0.93, green: c.1 * 0.93, blue: c.2 * 0.93, alpha: 1)
        ctx.fill(CGRect(x: 0, y: i, width: w, height: 9 + (i % 5)))
    }
    let box = aimSide * CGFloat(w)
    let s = min(box / CGFloat(img.width), box / CGFloat(img.height))
    let dw = CGFloat(img.width) * s, dh = CGFloat(img.height) * s
    let cy = CGFloat(h) * (1 - aimCenterY) // CoreGraphics y goes up
    ctx.draw(img, in: CGRect(x: (CGFloat(w) - dw) / 2, y: cy - dh / 2, width: dw, height: dh))
    if dim {
        ctx.setFillColor(red: 0, green: 0, blue: 0, alpha: 0.4)
        ctx.fill(CGRect(x: 0, y: 0, width: w, height: h))
    }
    return ctx.makeImage()!
}

/// Square crop centred on the aiming square, `side` times the image width.
func squareCrop(_ img: CGImage, side: CGFloat) -> CGImage {
    let w = CGFloat(img.width), h = CGFloat(img.height)
    let s = min(side * w, h)
    let cx = w / 2, cy = h * aimCenterY // cropping uses top-left origin
    var r = CGRect(x: cx - s / 2, y: cy - s / 2, width: s, height: s)
    r.origin.y = max(0, min(h - s, r.origin.y))
    return img.cropping(to: r.integral) ?? img
}

func classify(_ img: CGImage) -> [[Any]] {
    let request = VNClassifyImageRequest()
    let handler = VNImageRequestHandler(cgImage: img)
    guard (try? handler.perform([request])) != nil, let results = request.results else { return [] }
    return results.filter { $0.confidence >= 0.003 }.map { [$0.identifier, Double($0.confidence)] }
}

FileManager.default.createFile(atPath: outURL.path, contents: nil)
let out = try FileHandle(forWritingTo: outURL)
let fm = FileManager.default
var count = 0
for folder in try fm.contentsOfDirectory(atPath: photosURL.path).sorted() {
    let dir = photosURL.appendingPathComponent(folder)
    var isDir: ObjCBool = false
    guard fm.fileExists(atPath: dir.path, isDirectory: &isDir), isDir.boolValue else { continue }
    for (i, file) in try fm.contentsOfDirectory(atPath: dir.path).sorted().enumerated()
    where ["jpg", "jpeg", "png", "heic"].contains((file as NSString).pathExtension.lowercased()) {
        guard let img = loadUpright(dir.appendingPathComponent(file)) else { continue }
        let bg = (folder.unicodeScalars.reduce(0) { $0 + Int($1.value) } + i) % 4
        let sources: [(String, CGImage)] = [
            ("orig", img),
            ("phone", phoneShot(img, background: bg, dim: false)),
            ("dim", phoneShot(img, background: bg, dim: true)),
        ]
        for (srcName, s) in sources {
            let crops: [(String, CGImage)] = [
                ("full", s), ("aim", squareCrop(s, side: 0.55)), ("mid", squareCrop(s, side: 0.8)),
            ]
            for (cropName, c) in crops {
                let row: [String: Any] = ["food": folder, "file": file, "src": srcName,
                                          "crop": cropName, "labels": classify(c)]
                var data = try JSONSerialization.data(withJSONObject: row)
                data.append(0x0A)
                out.write(data)
            }
        }
        count += 1
        if count % 25 == 0 { print("\(count) photos done") }
    }
}
try out.close()
print("Done: \(count) photos -> \(outURL.path)")
