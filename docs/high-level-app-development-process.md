# The high-level app development process

This page is the short version of the whole course. It lists, in order, what I actually did to build Food Friend and get it onto my iPhone, using an AI coding assistant (I used Claude; Codex or any other "vibe coding" tool works the same way). You don't need to understand the code. Your job is to make the decisions, give clear instructions, check the results and write down each step. The numbered chapters explain each step in detail.

1. **Get a Mac and install Xcode.** Xcode is Apple's free tool for making iPhone apps, and it only runs on a Mac. Install it from the Mac App Store (it needs about 40 GB of space), open it once and let it finish installing its extras. ([Chapter 1](01-setting-up-your-mac.md))

2. **Set up Xcode with your Apple Account.** In Xcode, go to **Settings → Accounts** and sign in with the Apple Account you already use for the App Store. This gives you a free "Personal Team", which is what lets you put your own app on your own iPhone. You don't need the paid $99 Apple Developer Program.

3. **Plan the app before any code.** Write down who the app is for (for us, children with special needs), describe the app in one sentence, and sketch each screen on paper. Decide the important rules early: ours were big buttons, simple words, one choice per screen, and it works offline. ([Chapter 0](00-how-this-app-was-planned.md))

4. **Set up a GitHub repository and connect your AI assistant to it.** GitHub stores your project online and keeps every version, so you can always go back. Tell the AI to put all the work there, and download (clone) it onto your Mac.

5. **Ask the AI to build the basic app, and run it.** Ask it for a SwiftUI iPhone app with a start screen. Open the project in Xcode and press ▶ Run to see it in the Simulator, a pretend iPhone on your Mac. From here on, every change goes the same way: ask, run, check, give feedback. ([Chapter 2](02-your-first-iphone-app.md))

6. **Add the camera.** Ask the AI to add a camera screen with a frame that shows where to put the food. The app must explain why it needs the camera, and the iPhone asks the user for permission. ([Chapter 3](03-using-the-camera.md))

7. **Pick the foods Apple's built-in image recognizer already knows.** iPhones come with Apple Vision, which can name about 1,300 kinds of things. Ask the AI to list Vision's labels and shortlist about **50 foods** that children eat and that Vision can identify (fruits, vegetables, bread, and a few snacks). Using Vision means no training and no internet needed.

8. **Get the nutrition facts from an official source.** Tell the AI to pull calories, protein, carbs and fat for each food from the **USDA FoodData Central** database, which is free and public domain. Keep each food's USDA ID so anyone can check the numbers. Have the AI write a short, kid-friendly explanation and fun fact for each food, and read them all yourself. ([Chapter 6](06-adding-food-facts.md))

9. **Build friendly, accessible screens.** Ask for a result screen, a "not sure" screen, nutrition shown as pictures, reading out loud, VoiceOver labels and support for large text. Then test it with large text and VoiceOver turned on. ([Chapter 4](04-friendly-accessible-screens.md))

10. **Collect test photos with open licenses.** Have the AI find **5 photos of each food** (250 in total) from Wikimedia Commons and Flickr, using only photos labelled Creative Commons or public domain. Keep a credits file listing each photo's author and license. These photos are only for testing, never for the app itself. ([Chapter 7](07-testing-your-app.md))

11. **Measure how well it works.** Ask the AI for a small test program that runs all 250 photos through the same rule as the app and counts how many it gets right, gets wrong, or says "not sure". Now you have real numbers, like "84% right", instead of "it seems good".

12. **Tune the threshold and compare.** The app only names a food when Vision's confidence score is above a cut-off called the **threshold**. Run the test at **0.2, 0.3 and 0.4**, put the results side by side, and pick the best balance. A lower threshold names more foods but makes more mistakes. For children, a wrong answer is worse than "let's try again", so lean careful. Also look at the mistakes one by one: that's how we found that broad labels like "citrus fruit" needed a penalty, and that yogurt should be swapped for cookie.

13. **Put the app on your iPhone.** Plug the iPhone into the Mac, tap **Trust**, turn on **Developer Mode** in the iPhone's Settings, choose your iPhone at the top of Xcode and press ▶ Run. The first time, trust yourself as a developer in **Settings → General → VPN & Device Management**. With a free account the app works for 7 days, then you press ▶ Run again. ([Chapter 8](08-keeping-the-app-on-your-iphone.md))

14. **Test in real life and fix what you find.** Use the app on real food in a real kitchen. Ours said "not sure" far too often, because in a real photo the food only fills part of the picture. We made the test photos look like phone shots, which proved the problem (only 29% right), then had the app also look at a close-up of the aiming square. That raised it to 78%, with the threshold moved to **0.4** plus a "clear winner" rule. Always measure again after a change. ([Chapter 9](09-making-recognition-work-in-real-life.md))

15. **Document every step as you go.** After each step, write down what you asked for, what you decided and why, and the numbers you measured. Writing it at the time is much easier than remembering it later, and it lets someone else repeat your project.

16. **Write a one-page summary and prepare the demo.** Summarize the goal, how it works, the measured results, the limits and what you'd do next ([example](PROJECT-SUMMARY.md)). Reinstall the app on the day of the demo so it can't expire, and record a backup video in case the live demo misbehaves.
