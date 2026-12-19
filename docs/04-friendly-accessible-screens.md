# Chapter 4: Building friendly, accessible screens

**What you'll do:** see how the result screen, the "not sure" screen and the read-aloud voice are built, and check them with VoiceOver.
**Time:** about 45 minutes.
**By the end:** you understand how SwiftUI screens are put together and how to make them work for everyone.

## Why accessibility comes first

**Accessibility** means making an app usable by people with different abilities: people who can't see the screen, can't read yet, have trouble with small movements, or find busy screens overwhelming. For Food Friend's users it isn't an extra; it's the whole point. Apple builds lots of help into iOS, and an app only has to use it properly.

## Step 1: The screen flow

Open `Views/RootView.swift`. It keeps track of which screen is showing:

```swift
enum Screen {
    case start
    case camera
    case thinking(UIImage)
    case result(Food, UIImage)
    case notSure(guesses: [Food], UIImage)
}
```

An `enum` is a list of possibilities, and the app is always in exactly one of them. Some carry information along: `.result` carries the food and the photo, so the result screen knows what to show. When the camera takes a photo, the app switches to `.thinking`, asks the recognizer what the food is (chapter 5), then switches to `.result` or `.notSure`.

> **What just happened?** Keeping every screen in one list makes the app easy to follow: you can see every place a child can be, and how they get from one to the next.

## Step 2: The result card

Open `Views/ResultView.swift`. From top to bottom it shows:

1. The photo with the food's emoji in the corner.
2. The **callout**, like "This is a tomato!", in large bold text.
3. The **explanation**, one or two short sentences.
4. A **fun fact** in a yellow box with a star.
5. The **nutrition** card (`Views/NutritionView.swift`).
6. Two big buttons: **Hear it again** and **Find another food**.

Everything sits inside a `ScrollView`, so if someone uses very large text, they can scroll instead of having words cut off.

## Step 3: Nutrition as pictures

Numbers like "4.8 g carbohydrate" mean little to a young child. `NutritionView.swift` turns them into:

- 🔥 a **calorie** number, in large text;
- three colored tiles: ⚡️ **Carbs** "give energy", 💪 **Protein** "builds muscles", 🫒 **Fat** "stores energy", each with its grams;
- a **More details** section, closed by default, with the serving size and fiber for grown-ups.

## Step 4: Reading out loud

Open `Speech/Speaker.swift`. iOS has a built-in voice called `AVSpeechSynthesizer`:

```swift
let utterance = AVSpeechUtterance(string: text)
utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.9   // a bit slower
synthesizer.speak(utterance)
```

The result screen speaks the callout, explanation and fun fact as soon as it appears, and **Hear it again** repeats it. The audio is set to `.playback` so the voice works even when the phone's silent switch is on.

There's one special case: if **VoiceOver** is already running, two voices talking at once would be confusing. So the app hands its sentence to VoiceOver instead (`UIAccessibility.post(notification: .announcement, ...)`).

## Step 5: Labels for VoiceOver

VoiceOver reads each item on screen. Pictures and emoji would be read as gibberish ("tomato emoji, image"), so the app tells VoiceOver what to do:

- `.accessibilityHidden(true)` on decorations like emoji, so they're skipped.
- `.accessibilityLabel("Carbs: 5 g. Carbs give energy.")` gives a clear sentence for each nutrition tile.
- `.accessibilityHint("Takes a photo of the food")` explains what a button does.
- `.accessibilityAddTraits(.isHeader)` marks the food's name as a heading, so VoiceOver users can jump to it.

## Step 6: Big text and calm motion

- Fonts use **text styles** like `.largeTitle` and `.title2` rather than fixed sizes. These grow automatically when someone turns up the text size in Settings → Accessibility → Display & Text Size → Larger Text.
- `@Environment(\.accessibilityReduceMotion)` tells the app whether Reduce Motion is on; if so, screens change without animating.
- A gentle **haptic** (a small vibration) confirms each photo and each result, which helps people who can't hear well.

## Step 7: The "not sure" screen

Open `Views/NotSureView.swift`. When the app isn't confident, it doesn't guess. It says "Hmm, I'm not sure!" and, if it has ideas, shows up to two big picture buttons ("Is it one of these?"). Tapping one shows that food's result card. There's no red, no ✗ and no "wrong": just a friendly way to try again.

## Step 8: A settings panel for grown-ups

Parents and teachers may want to turn the voice off or hide nutrition. A settings button would tempt children, so the panel is hidden: **press and hold the words "Food Friend" on the start screen for 2 seconds** (`Views/GrownUpSettingsView.swift`). VoiceOver users can open it from the Actions menu on the title instead. The switches are saved with `@AppStorage`, which remembers small settings even after the app closes.

## Step 9: Check it yourself

1. Run the app on your iPhone and photograph a banana or an apple.
2. Turn on **VoiceOver** (Settings → Accessibility → VoiceOver) and swipe right through the result screen. Does every item make sense when heard, without looking?
3. Turn VoiceOver off. Set the text size to the largest (Settings → Accessibility → Display & Text Size → Larger Text) and check nothing is cut off.
4. In Xcode, open **Xcode → Open Developer Tool → Accessibility Inspector**, choose your iPhone or the Simulator, and click **Run Audit**. It lists problems such as buttons without labels or text with low contrast.

## Common problems

- **No voice.** Turn up the volume. If the voice is still silent, check Settings → Accessibility → Spoken Content → Voices has an English voice downloaded.
- **Two voices at once.** That happens only if VoiceOver is on and the app didn't notice; turn VoiceOver off and on again.
- **Text cut off at the largest size.** Make sure the screen is inside a `ScrollView` and uses text styles, not fixed sizes.

**Next:** [Chapter 5: Teaching the app to see](05-teaching-the-app-to-see.md)
