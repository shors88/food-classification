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

1. A big **colored banner** with the photo in a circle, the food's emoji, a label for its kind (FRUIT, VEGETABLE, GRAIN…) and the **callout**, like "This is a tomato!", in large white letters. The banner's color matches the kind of food: red for fruit, green for vegetables, amber for grains.
2. The **explanation** on a white card.
3. A **fun fact** on a soft yellow card with a star.
4. The **nutrition** card (`Views/NutritionView.swift`).
5. Two big buttons: **Hear it again** (blue) and **Find another food** (orange).

Everything sits inside a `ScrollView`, so if someone uses very large text, they can scroll instead of having words cut off.

## Step 3: Nutrition as pictures

Numbers like "4.8 g carbohydrate" mean little to a young child. `NutritionView.swift` turns them into:

- 🔥 a **calorie** number, in large text;
- three bold colored tiles with white text: ⚡️ **Carbs** "give energy" (orange), 💪 **Protein** "builds muscles" (blue), 🫒 **Fat** "stores energy" (purple), each with its grams;
- a **More details for grown-ups** section, closed by default, with the serving size, fiber and the data source.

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
- At the very largest text sizes, screens would run off the bottom. So every screen can **scroll** when needed (`FitOrScroll` in `Theme.swift`), the three nutrition tiles **stack** on top of each other instead of sitting side by side, and the decorative emoji on the start screen hide so they don't collide with the words.
- When a long result scrolls, a frosted strip fades in behind the clock and battery (`statusBarBackground()` in `Theme.swift`) so text never runs into them. The strip only appears once you start scrolling, so the colored background looks clean when the screen first opens. The start screen and the "no camera" screen get it too, because with the largest text size they scroll as well.
- With the largest text size the nutrition tiles stack on top of each other. Side by side, each tile keeps room for two lines of words so the tiles line up; stacked, there is nothing to line up with, so that empty space is dropped.
- `@Environment(\.accessibilityReduceMotion)` tells the app whether Reduce Motion is on; if so, screens change without animating.
- A gentle **haptic** (a small vibration) confirms each photo and each result, which helps people who can't hear well.

## Step 7: The "not sure" screen

Open `Views/NotSureView.swift`. When the app isn't confident, it doesn't guess. It says "Hmm, I'm not sure!" and, if it has ideas, shows up to two big picture buttons ("Is it one of these?"). Tapping one shows that food's result card. There's no red, no ✗ and no "wrong": just a friendly way to try again.

## Step 8: Colors, contrast and Dark Mode (a real bug and its fix)

The first version of Food Friend looked fine in Xcode, but on a real iPhone the text was **white on a pale yellow background** and almost impossible to read. Here's why, because it's one of the most common mistakes in app design.

**What went wrong.** iPhones have a **Dark Mode** (Settings → Display & Brightness). In Dark Mode, iOS automatically turns the "normal" text color (`.primary`) from black to white, expecting a dark background. But Food Friend had a fixed light cream background. Result: white text on a light background.

**The fix, in three parts** (see `Theme.swift`):

1. **Choose every color on purpose.** Text uses `Theme.ink`, a very dark navy, instead of `.primary`, so it never changes on its own.
2. **Check contrast.** The guideline for readable text (WCAG AA) is a **contrast ratio of at least 4.5 to 1** between text and background. Each color in `Theme.swift` has its ratio noted next to it; for example, white text on the deep teal button is about 5.5 to 1. You can check any two colors with a free online "contrast checker".
3. **Decide on light or dark.** Food Friend is designed as a bright, colorful app, so it always draws in light mode, set with one line in `FoodFriendApp.swift`: `.preferredColorScheme(.light)`.

> **Try it yourself:** on your iPhone, switch Dark Mode on and off (Control Center → hold the brightness slider → Dark Mode) and check every screen is still easy to read. Always test both.

**Making it less bland.** The redesign also added:

- **Rounded, heavy fonts** (`design: .rounded`), which look friendlier to children.
- **Color with meaning:** each kind of food has its own color, used on its result banner and guess buttons.
- **Cards with soft shadows** to group information, instead of everything floating on one background.
- **Icons on every button** (a camera, a speaker), so the meaning is clear even without reading.
- **A mascot** (the smiling apple from the app icon) and a few food emoji in the start screen's background. They stay still, so nothing moves unexpectedly.

## Step 9: A settings panel for grown-ups

Parents and teachers may want to turn the voice off, slow it down, or hide nutrition (`Views/GrownUpSettingsView.swift`). The settings must be easy for a grown-up to find but hard for a child to open by accident, so:

- There is a small **gear button** in the top corner of the start screen. A quick tap only shows a hint, "Grown-ups: hold for 2 seconds". **Pressing and holding it for 2 seconds** opens Settings, while a teal ring fills up around the gear so the grown-up can see it working. Children usually tap and move on, so they rarely get in.
- Pressing and holding the words "Food Friend" for 2 seconds also works.
- **VoiceOver** users can't easily press and hold, so for them the gear is a normal button ("Grown-up settings") that opens with a double-tap. A child using VoiceOver could open it too; that's an accepted trade-off, because a locked-out grown-up is worse.
- The gear grows with the phone's text size (`@ScaledMetric`), up to a limit of 64 points so it never takes over the screen. Normally it floats in the top corner as an *overlay*, so adding it didn't push the rest of the screen down. At the largest text sizes it moves into the scrolling content instead, so it can never cover the title. The hint also floats just below the gear, so nothing jumps when it appears.
- Checking in the Simulator found that the first version of the gear sat on top of a background carrot, and its hint broke "sec-onds" in half at the largest text size. Both were fixed by moving the carrot and giving the hint a fixed width below the gear.

Inside Settings:

- **Read results out loud** turns the voice on or off.
- **Voice speed: Normal or Slow.** Some children need more time to follow speech. Normal is already a little slower than the iPhone's usual voice (90%); Slow is 70%. **Hear the voice** plays a short sample so a grown-up can pick. The speed is passed to `AVSpeechUtterance.rate` in `Speech/Speaker.swift`. (With VoiceOver on, VoiceOver's own speed setting is used instead.)
- **Show nutrition** hides or shows the nutrition card.

The choices are saved with `@AppStorage`, which remembers small settings even after the app closes.

**Design lesson:** a hidden feature that nobody can find might as well not exist. The first version hid Settings behind the title with no visible clue. Adding a visible gear, protected by a hold, keeps it child-safe *and* discoverable.

## Step 10: Check it yourself

1. Run the app on your iPhone and photograph a banana or an apple.
2. Turn on **VoiceOver** (Settings → Accessibility → VoiceOver) and swipe right through the result screen. Does every item make sense when heard, without looking?
3. Turn VoiceOver off. Set the text size to the largest (Settings → Accessibility → Display & Text Size → Larger Text, then switch on **Larger Accessibility Sizes** and drag the slider all the way right) and check nothing is cut off. Testing Food Friend this way found six problems, from a cut-off sentence on the start screen to a label that split into "VEG-ETABLE", all fixed before release.
4. In Xcode, open **Xcode → Open Developer Tool → Accessibility Inspector**, choose your iPhone or the Simulator, and click **Run Audit**. It lists problems such as buttons without labels or text with low contrast.

## Common problems

- **No voice.** Turn up the volume. If the voice is still silent, check Settings → Accessibility → Spoken Content → Voices has an English voice downloaded.
- **Two voices at once.** That happens only if VoiceOver is on and the app didn't notice; turn VoiceOver off and on again.
- **Text is hard to read, or white on a light background.** Some text is using `.primary` or `.secondary` instead of a `Theme` color. See Step 8.
- **Text cut off at the largest size.** Make sure the screen is inside a `ScrollView` and uses text styles, not fixed sizes.

**Next:** [Chapter 5: Teaching the app to see](05-teaching-the-app-to-see.md)
