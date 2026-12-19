import SwiftUI

/// Every color, font and shape the app uses, kept in one place.
///
/// Colors are set explicitly (not "primary" or "secondary") so text stays dark and
/// readable even when the iPhone is in Dark Mode. All text colors pass WCAG AA
/// contrast (4.5 : 1 or better) on the backgrounds they're used on.
enum Theme {
    // MARK: Colors
    /// Main text: very dark navy, softer than pure black.
    static let ink = Color(red: 0.11, green: 0.14, blue: 0.24)
    /// Supporting text: dark slate (7 : 1 on white).
    static let inkSoft = Color(red: 0.28, green: 0.33, blue: 0.42)
    /// Main action color: deep teal (white text on it is 5.5 : 1).
    static let teal = Color(red: 0.06, green: 0.46, blue: 0.43)
    /// Camera button and highlights: deep orange (white text on it is 4.8 : 1).
    static let orange = Color(red: 0.78, green: 0.29, blue: 0.05)
    /// Second action color: strong blue (white text on it is 6.7 : 1).
    static let blue = Color(red: 0.11, green: 0.31, blue: 0.85)
    /// Cards sit on top of the colored backgrounds.
    static let card = Color.white

    /// Soft sky-to-mint background for most screens.
    static let skyGradient = LinearGradient(
        colors: [Color(red: 0.80, green: 0.92, blue: 1.00), Color(red: 0.85, green: 0.97, blue: 0.90)],
        startPoint: .top, endPoint: .bottom)

    // MARK: Sizes
    /// Minimum height for anything a child taps (larger than Apple's 44-point minimum).
    static let tapHeight: CGFloat = 76
    static let cornerRadius: CGFloat = 28

    // MARK: Fonts
    /// Rounded letters look friendlier. Text styles grow with the phone's text-size setting.
    static func font(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        .system(style, design: .rounded, weight: weight)
    }
}

extension Food.Category {
    /// Each kind of food has its own color, used for its result screen.
    var color: Color {
        switch self {
        case .fruit: Color(red: 0.86, green: 0.15, blue: 0.27)      // berry red
        case .vegetable: Color(red: 0.10, green: 0.47, blue: 0.17)  // leafy green
        case .grain: Color(red: 0.62, green: 0.36, blue: 0.00)      // toasty amber
        case .dairy: Color(red: 0.11, green: 0.31, blue: 0.85)      // milk blue
        case .protein: Color(red: 0.49, green: 0.23, blue: 0.80)    // grape purple
        case .snack: Color(red: 0.78, green: 0.29, blue: 0.05)      // orange
        case .drink: Color(red: 0.03, green: 0.47, blue: 0.62)      // water blue
        }
    }

    /// A light version of the color for backgrounds.
    var tint: Color { color.opacity(0.14) }

    var label: String {
        switch self {
        case .fruit: "Fruit"
        case .vegetable: "Vegetable"
        case .grain: "Grain"
        case .dairy: "Dairy"
        case .protein: "Protein"
        case .snack: "Snack"
        case .drink: "Drink"
        }
    }
}

/// A big, rounded, high-contrast button with an optional icon, used for every main action.
struct BigButtonStyle: ButtonStyle {
    var color: Color = Theme.teal

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.font(.title2, weight: .bold))
            .multilineTextAlignment(.center)
            .foregroundStyle(.white)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, minHeight: Theme.tapHeight)
            .padding(.horizontal, 24)
            .background(color, in: RoundedRectangle(cornerRadius: 30, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 30, style: .continuous).strokeBorder(.white.opacity(0.35), lineWidth: 2))
            .shadow(color: color.opacity(0.35), radius: configuration.isPressed ? 2 : 8, y: configuration.isPressed ? 1 : 5)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
    }
}

/// A white rounded card with a soft shadow.
struct CardModifier: ViewModifier {
    var padding: CGFloat = 20
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous))
            .shadow(color: .black.opacity(0.08), radius: 12, y: 6)
    }
}

extension View {
    func card(padding: CGFloat = 20) -> some View { modifier(CardModifier(padding: padding)) }

    /// Put this on a ScrollView. Once the person scrolls, a frosted strip fades in
    /// behind the clock and battery, so scrolling text never collides with them.
    /// Before scrolling the strip is invisible, so the colored background stays clean.
    func statusBarBackground() -> some View { modifier(StatusBarStrip()) }
}

private struct StatusBarStrip: ViewModifier {
    @State private var scrolled = false

    func body(content: Content) -> some View {
        content
            .onScrollGeometryChange(for: Bool.self) { geo in
                geo.contentOffset.y + geo.contentInsets.top > 2
            } action: { _, isScrolled in
                scrolled = isScrolled
            }
            .safeAreaInset(edge: .top, spacing: 0) {
                Color.clear
                    .frame(height: 0)
                    .background(Material.regularMaterial.opacity(scrolled ? 1 : 0), ignoresSafeAreaEdges: .top)
                    .animation(.easeInOut(duration: 0.2), value: scrolled)
            }
    }
}

/// A screen that fills the display normally, and scrolls when the text is too big to fit.
struct FitOrScroll<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                content
                    .frame(maxWidth: .infinity, minHeight: geo.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .statusBarBackground()
        }
    }
}
