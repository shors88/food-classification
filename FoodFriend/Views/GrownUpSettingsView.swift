import SwiftUI

/// A small settings panel for parents and teachers.
/// It's opened by pressing and holding the gear button (or the app's name)
/// for 2 seconds, so children don't open it by accident.
struct GrownUpSettingsView: View {
    @AppStorage("voiceOn") private var voiceOn = true
    @AppStorage(Speaker.slowVoiceKey) private var slowVoice = false
    @AppStorage("showNutrition") private var showNutrition = true
    @Environment(\.dismiss) private var dismiss

    private let foodCount = FoodLibrary.loadBundled().foods.count

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle("Read results out loud", isOn: $voiceOn)
                    if voiceOn {
                        Picker("Voice speed", selection: $slowVoice) {
                            Text("Normal").tag(false)
                            Text("Slow").tag(true)
                        }
                        .pickerStyle(.segmented)
                        .accessibilityLabel("Voice speed")
                        Button {
                            Speaker.shared.speak("Hi! I'm Food Friend. This is how I sound.")
                        } label: {
                            Label("Hear the voice", systemImage: "speaker.wave.2.fill")
                        }
                    }
                } header: {
                    Text("Voice")
                } footer: {
                    Text("Slow gives children more time to follow along. When VoiceOver is on, results are announced through VoiceOver instead, at the VoiceOver speed.")
                }

                Section {
                    Toggle("Show nutrition", isOn: $showNutrition)
                }

                Section("About") {
                    LabeledContent("Foods it knows", value: "\(foodCount)")
                    LabeledContent("Version", value: Bundle.main.appVersion)
                    Text("Photos are looked at on this iPhone and never sent anywhere. Food Friend has no accounts and no tracking.")
                }

                Section("Sources") {
                    Text("Nutrition: USDA FoodData Central (SR Legacy), public domain.")
                    Text("Food recognition: Apple Vision, built into iOS.")
                    Text("Explanations and fun facts were written for Food Friend.")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .tint(Theme.teal)
            .onDisappear { Speaker.shared.stop() }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

extension Bundle {
    var appVersion: String {
        let version = infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}

#Preview {
    GrownUpSettingsView()
}
