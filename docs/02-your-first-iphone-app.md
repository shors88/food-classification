# Chapter 2: Your first iPhone app

**What you'll do:** understand how a SwiftUI screen is written, change it, and run the app in the Simulator and on your own iPhone.
**Time:** about 45 minutes.
**By the end:** Food Friend's start screen is running on your iPhone.

## Step 1: Meet the project's files

In Xcode's Navigator (left side), open the `FoodFriend` folder. These are the files that matter for now:

| File | What it does |
| --- | --- |
| `FoodFriendApp.swift` | The starting point. iOS runs this first, and it shows `RootView`. |
| `Views/RootView.swift` | Decides which screen is showing: start, camera or photo. |
| `Views/StartView.swift` | The first screen, with the big "Let's look!" button. |
| `Theme.swift` | The app's colors and the style for big buttons. |
| `Assets.xcassets` | Pictures and colors, such as the app icon and the main green. |

> **What just happened?** An app is a set of files that each do one job. Keeping each screen in its own file makes it easier to find and change things.

## Step 2: Read a SwiftUI screen

Open `Views/StartView.swift`. Here is the important part, simplified:

```swift
VStack(spacing: 32) {
    Text("🥕")
    Text("Food Friend")
        .font(.largeTitle.bold())
    Text("Show me a food and I'll tell you all about it!")
    Button("Let's look!", action: onStart)
        .buttonStyle(BigButtonStyle())
}
```

Read it like a recipe:

- `VStack` means **stack things vertically**, one under another, with 32 points of space between them.
- `Text("…")` shows words on screen.
- `.font(.largeTitle.bold())` is a **modifier**: it changes how the thing above it looks. Modifiers always start with a dot.
- `Button("Let's look!", action: onStart)` makes a button. When it's tapped, it runs `onStart`, which moves to the camera screen.

> **What just happened?** SwiftUI is *declarative*: you describe what the screen should contain, and SwiftUI works out how to draw it. You never have to say "draw a pixel here".

## Step 3: Change something and watch the preview

1. Make sure the **Canvas** is showing on the right (menu bar: **Editor → Canvas**).
2. In `StartView.swift`, change `"Food Friend"` to `"Food Friend, hello!"`.
3. Watch the preview update by itself.
4. Change it back to `"Food Friend"` when you're done.

Try changing the 🥕 to another food emoji too. Small experiments like this are the fastest way to learn.

## Step 4: Run the app in the Simulator

1. At the top of the Xcode window, find the **device menu** (it shows a phone name such as "iPhone 17"). Click it and pick any iPhone under **iOS Simulators**.
2. Press the **▶ Run** button (or ⌘ + R).
3. Wait while Xcode builds. The first build takes a minute or two. A pretend iPhone opens and Food Friend starts.
4. Tap **Let's look!**. The Simulator has no camera, so the app offers **Use a pretend photo**. Tap it to see the next screen.

> 📸 *Screenshot to add: Food Friend's start screen in the Simulator.*

> **What just happened?** Xcode *built* the app (turned your Swift code into something an iPhone understands), installed it on the Simulator, and opened it.

## Step 5: Run the app on your own iPhone

Running on a real iPhone is free with your Apple Account.

1. **Plug your iPhone into your Mac** with its cable. If the iPhone asks "Trust This Computer?", tap **Trust** and enter your passcode.
2. **Turn on Developer Mode** on the iPhone: open **Settings → Privacy & Security → Developer Mode**, switch it on, and restart when asked. (If you don't see it, run the app once from Xcode first, then look again.)
3. **Set up signing** in Xcode:
    1. Click the blue **FoodFriend** project icon at the very top of the Navigator.
    2. Under **Targets**, select **FoodFriend**, then open the **Signing & Capabilities** tab.
    3. Make sure **Automatically manage signing** is ticked.
    4. In **Team**, choose your name **(Personal Team)**.
    5. If Xcode complains the **Bundle Identifier** is taken, change `com.shors88.FoodFriend` to something unique, such as `com.yourname.FoodFriend`.
4. In the device menu at the top, choose **your iPhone** instead of a Simulator.
5. Press **▶ Run**.
6. The first time, the iPhone may refuse to open the app because the developer isn't trusted. On the iPhone, go to **Settings → General → VPN & Device Management**, tap your Apple Account under Developer App, and tap **Trust**. Then press ▶ Run again.

Food Friend is now on your iPhone's home screen!

> 📸 *Screenshot to add: Signing & Capabilities with a Personal Team selected.*

> **What just happened?** Apple only lets iPhones open apps that are *signed*, meaning Apple knows who made them. Your free Personal Team signs the app for your own devices. Apps signed this way stop opening after 7 days; just press ▶ Run again to reinstall.

## Common problems

- **"Signing for FoodFriend requires a development team."** You skipped Step 5.3. Pick your Personal Team.
- **"Failed to register bundle identifier."** Someone else already uses that name. Change the Bundle Identifier to something unique (Step 5.3.5).
- **Your iPhone doesn't appear in the device menu.** Unplug and replug it, unlock it, and tap Trust if asked. Also check Developer Mode is on.
- **"Untrusted Developer" on the iPhone.** Do Step 5.6.
- **The preview says "Cannot preview in this file".** Press ⌘ + B to build once, then click Resume above the preview.
- **The app stopped opening after a week.** That's the 7-day limit of the free Personal Team. Plug in and press ▶ Run again.

**Next:** [Chapter 3: Using the camera](03-using-the-camera.md)
