import SwiftUI

/// The starting point of the app. iOS runs this first.
@main
struct FoodFriendApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                // The app uses its own bright colors, so it always draws in light mode.
                .preferredColorScheme(.light)
        }
    }
}
