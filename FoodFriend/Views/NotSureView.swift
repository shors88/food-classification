import SwiftUI

/// Shown when the app isn't sure. Friendly, never an error.
struct NotSureView: View {
    var guesses: [Food]
    var photo: UIImage
    var onPick: (Food) -> Void
    var onTryAgain: () -> Void

    @AppStorage("voiceOn") private var voiceOn = true

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                ZStack(alignment: .topTrailing) {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 200, height: 200)
                        .clipShape(Circle())
                        .overlay(Circle().strokeBorder(.white, lineWidth: 6))
                        .shadow(color: .black.opacity(0.12), radius: 12, y: 6)
                    Text("🤔")
                        .font(.system(size: 60))
                        .offset(x: 16, y: -10)
                }
                .accessibilityHidden(true)
                .padding(.top, 16)

                Text("Hmm, I'm not sure!")
                    .font(Theme.font(.largeTitle, weight: .heavy))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)

                Text(guesses.isEmpty
                     ? "Try moving closer, or turn the food so I can see it better."
                     : "Is it one of these? Tap it, or try again.")
                    .font(Theme.font(.title2, weight: .semibold))
                    .foregroundStyle(Theme.inkSoft)
                    .multilineTextAlignment(.center)

                ForEach(guesses) { food in
                    Button {
                        onPick(food)
                    } label: {
                        HStack(spacing: 16) {
                            Text(food.emoji)
                                .font(.system(size: 40))
                                .frame(width: 60, height: 60)
                                .background(.white, in: Circle())
                                .accessibilityHidden(true)
                            Text(food.name)
                            Spacer(minLength: 0)
                        }
                        .padding(.leading, -8)
                    }
                    .buttonStyle(BigButtonStyle(color: food.category.color))
                    .accessibilityHint("Shows facts about \(food.name.lowercased())")
                }

                Button(action: onTryAgain) {
                    Label("Try again", systemImage: "camera.fill")
                }
                .buttonStyle(BigButtonStyle(color: Theme.teal))
            }
            .padding(24)
        }
        .statusBarBackground()
        .background(Color(red: 1.0, green: 0.93, blue: 0.80).ignoresSafeArea())
        .onAppear {
            guard voiceOn, !UIAccessibility.isVoiceOverRunning else { return }
            Speaker.shared.speak(guesses.isEmpty
                                 ? "Hmm, I'm not sure! Try moving closer."
                                 : "Hmm, I'm not sure! Is it one of these?")
        }
        .onDisappear { Speaker.shared.stop() }
    }
}

#Preview {
    NotSureView(guesses: [.preview], photo: PretendPhoto.make(), onPick: { _ in }, onTryAgain: {})
}
