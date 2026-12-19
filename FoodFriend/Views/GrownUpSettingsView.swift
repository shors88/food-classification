import SwiftUI

/// A small settings panel for parents and teachers.
/// It's opened by pressing and holding the app's name for 2 seconds,
/// so children don't open it by accident.
struct GrownUpSettingsView: View {
    @AppStorage("voiceOn") private var voiceOn = true
    @AppStorage("showNutrition") private var showNutrition = true
    @Environment(\.dismiss) private var dismiss

    private let foodCount = FoodLibrary.loadBundled().foods.count

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle("Read results out loud", isOn: $voiceOn)
                    Toggle("Show nutrition", isOn: $showNutrition)
                } footer: {
                    Text("When VoiceOver is on, results are announced through VoiceOver instead.")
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
