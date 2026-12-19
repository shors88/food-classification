import SwiftUI

/// The first screen: a friendly mascot, a greeting and one big button.
struct StartView: View {
    var onStart: () -> Void
    @State private var showSettings = ProcessInfo.processInfo.arguments.contains("-demoSettings")
    @Environment(\.dynamicTypeSize) private var textSize
    /// 48 points at normal text size, growing and shrinking with the phone's text-size setting.
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize: CGFloat = 48

    var body: some View {
        ZStack {
            Theme.skyGradient.ignoresSafeArea()
            // The background emoji would collide with very large text, so they hide then.
            if !textSize.isAccessibilitySize {
                FloatingFoods()
            }

            FitOrScroll {
            VStack(spacing: 24) {
                HStack {
                    Spacer()
                    SettingsGear { showSettings = true }
                }

                Spacer()

                Image("Mascot")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200, height: 200)
                    .clipShape(Circle())
                    .overlay(Circle().strokeBorder(.white, lineWidth: 6))
                    .shadow(color: .black.opacity(0.15), radius: 16, y: 8)
                    .accessibilityHidden(true)

                Text("Food Friend")
                    .font(.system(size: titleSize, weight: .heavy, design: .rounded))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Theme.ink)
                    // Grown-ups: press and hold the name for 2 seconds to open settings.
                    .onLongPressGesture(minimumDuration: 2) { showSettings = true }
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityAction(named: "Grown-up settings") { showSettings = true }

                Text("Show me a food and I'll tell you all about it!")
                    .font(Theme.font(.title2, weight: .semibold))
                    .foregroundStyle(Theme.inkSoft)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer()

                Button(action: onStart) {
                    Label("Let's look!", systemImage: "camera.fill")
                }
                .buttonStyle(BigButtonStyle(color: Theme.orange))
                .accessibilityHint("Opens the camera")
            }
            .padding(32)
            }
        }
        .sheet(isPresented: $showSettings) { GrownUpSettingsView() }
    }
}

/// A small gear in the corner for parents and teachers. A quick tap only shows a hint;
/// pressing and holding for 2 seconds (while a ring fills up) opens Settings,
/// so children don't open it by accident. VoiceOver users open it directly.
private struct SettingsGear: View {
    var open: () -> Void
    @State private var pressing = false
    @State private var showHint = false
    @ScaledMetric(relativeTo: .title2) private var size: CGFloat = 48

    var body: some View {
        HStack(spacing: 8) {
            if showHint {
                Text("Grown-ups: hold for 2 seconds")
                    .font(Theme.font(.subheadline, weight: .bold))
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(.white, in: Capsule())
                    .fixedSize(horizontal: false, vertical: true)
                    .transition(.opacity)
            }
            Image(systemName: "gearshape.fill")
                .font(.system(size: size * 0.5, weight: .bold))
                .foregroundStyle(Theme.inkSoft)
                .frame(width: size, height: size)
                .background(.white.opacity(0.85), in: Circle())
                .overlay(
                    // Fills up over 2 seconds while a grown-up holds the button.
                    Circle()
                        .trim(from: 0, to: pressing ? 1 : 0)
                        .stroke(Theme.teal, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .animation(pressing ? .linear(duration: 2) : .easeOut(duration: 0.2), value: pressing)
                )
                .contentShape(Circle())
                .onLongPressGesture(minimumDuration: 2) {
                    pressing = false
                    open()
                } onPressingChanged: { isPressing in
                    pressing = isPressing
                }
                .simultaneousGesture(TapGesture().onEnded { flashHint() })
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Grown-up settings")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { open() }
    }

    private func flashHint() {
        withAnimation { showHint = true }
        Task {
            try? await Task.sleep(for: .seconds(3))
            withAnimation { showHint = false }
        }
    }
}

/// A few food emoji scattered in the background for a playful, colorful feel.
/// They stay still, so nothing moves unexpectedly.
private struct FloatingFoods: View {
    private struct Item: Identifiable {
        let emoji: String
        let x: CGFloat      // 0 = left edge, 1 = right edge
        let y: CGFloat      // 0 = top, 1 = bottom
        let angle: Double
        var id: String { emoji }
    }

    private let items = [
        Item(emoji: "🍎", x: 0.12, y: 0.10, angle: -12), Item(emoji: "🥕", x: 0.86, y: 0.14, angle: 15),
        Item(emoji: "🍌", x: 0.10, y: 0.46, angle: 10), Item(emoji: "🥦", x: 0.90, y: 0.44, angle: -8),
        Item(emoji: "🍓", x: 0.16, y: 0.74, angle: 18), Item(emoji: "🧀", x: 0.86, y: 0.70, angle: -14)
    ]

    var body: some View {
        GeometryReader { geo in
            ForEach(items) { item in
                Text(item.emoji)
                    .font(.system(size: 52))
                    .rotationEffect(.degrees(item.angle))
                    .opacity(0.55)
                    .position(x: geo.size.width * item.x, y: geo.size.height * item.y)
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

#Preview {
    StartView {}
}
