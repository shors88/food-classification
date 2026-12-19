import UIKit

/// A stand-in photo for devices without a camera, like the Xcode Simulator.
enum PretendPhoto {
    static func make(emoji: String = "🍅") -> UIImage {
        let size = CGSize(width: 600, height: 600)
        return UIGraphicsImageRenderer(size: size).image { context in
            UIColor(red: 0.99, green: 0.93, blue: 0.85, alpha: 1).setFill()
            context.fill(CGRect(origin: .zero, size: size))
            let emoji = emoji as NSString
            let font = UIFont.systemFont(ofSize: 360)
            let textSize = emoji.size(withAttributes: [.font: font])
            emoji.draw(at: CGPoint(x: (size.width - textSize.width) / 2,
                                   y: (size.height - textSize.height) / 2),
                       withAttributes: [.font: font])
        }
    }
}
