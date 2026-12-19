import SwiftUI

/// Colors and sizes used across the app, kept in one place so the look stays consistent.
enum Theme {
    /// Deep green with strong contrast against white text (passes WCAG AA).
    static let primary = Color.accentColor
    /// Soft, calm background color.
    static let background = Color(red: 0.98, green: 0.96, blue: 0.91)
    /// Minimum height for anything a child taps (larger than Apple's 44-point minimum).
    static let tapHeight: CGFloat = 72
}

/// A big, rounded, high-contrast button used for every main action.
struct BigButtonStyle: ButtonStyle {
    var color: Color = Theme.primary

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title2.bold())
            .multilineTextAlignment(.center)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: Theme.tapHeight)
            .padding(.horizontal, 24)
            .background(color, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .opacity(configuration.isPressed ? 0.8 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}
