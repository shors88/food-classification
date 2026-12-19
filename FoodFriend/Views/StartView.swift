import SwiftUI

/// The first screen: a friendly greeting and one big button.
struct StartView: View {
    var onStart: () -> Void
    @State private var showSettings = false

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            Text("🥕")
                .font(.system(size: 120))
                .accessibilityHidden(true)

            Text("Food Friend")
                .font(.largeTitle.bold())
                .foregroundStyle(.primary)
                // Grown-ups: press and hold the name for 2 seconds to open settings.
                .onLongPressGesture(minimumDuration: 2) { showSettings = true }
                .accessibilityAddTraits(.isHeader)
                .accessibilityAction(named: "Grown-up settings") { showSettings = true }

            Text("Show me a food and I'll tell you all about it!")
                .font(.title2)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            Spacer()

            Button("Let's look!", action: onStart)
                .buttonStyle(BigButtonStyle())
                .accessibilityHint("Opens the camera")
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background.ignoresSafeArea())
        .sheet(isPresented: $showSettings) { GrownUpSettingsView() }
    }
}

#Preview {
    StartView {}
}
