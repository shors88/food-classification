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
            VStack(spacing: 24) {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 200, height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .accessibilityHidden(true)

                Text("Hmm, I'm not sure!")
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)

                Text(guesses.isEmpty
                     ? "Try moving closer, or turning the food so I can see it better."
                     : "Is it one of these? Tap it, or try again.")
                    .font(.title2)
                    .multilineTextAlignment(.center)

                ForEach(guesses) { food in
                    Button {
                        onPick(food)
                    } label: {
                        HStack(spacing: 16) {
                            Text(food.emoji).font(.system(size: 44)).accessibilityHidden(true)
                            Text(food.name)
                        }
                    }
                    .buttonStyle(BigButtonStyle(color: .blue))
                    .accessibilityHint("Shows facts about \(food.name.lowercased())")
                }

                Button("Try again", action: onTryAgain)
                    .buttonStyle(BigButtonStyle())
            }
            .padding(24)
        }
        .background(Theme.background.ignoresSafeArea())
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
