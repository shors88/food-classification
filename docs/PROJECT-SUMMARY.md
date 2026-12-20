# Food Friend: project summary

**Shaurya** · Intro project for Dr. Chamith Rajapakse's lab, University of Pennsylvania · December 2026
Code and full beginner course: [github.com/shors88/food-classification](https://github.com/shors88/food-classification)

## Goal

Help children, including children with special needs, learn about the foods around them. A child points an iPhone at a food and taps one big button. Food Friend names the food, explains it in one or two simple sentences, shares a fun fact, and shows calories, carbs, protein and fat as colorful picture tiles. Everything is read aloud.

## How it works

1. **Camera.** The app takes one photo (AVFoundation). There is no live guessing, so the screen stays calm.
2. **Recognition.** Apple's built-in Vision image classifier scores the photo against 1,303 everyday labels, **on the phone**. No photo is uploaded, no account is needed, and it works offline.
3. **Matching.** The app maps Vision's labels to 50 foods (fruits, vegetables, breads and grains, and a few snacks). Broad labels such as "citrus fruit" or "melon" count for a little less, so "lemon" beats "orange" when both appear.
4. **Deciding.** Vision looks at the whole photo and at a close-up of the aiming square, and each food keeps its best score. If the best food scores at least 0.4, or at least 0.1 and three times the next food, the app shows that food. Otherwise it says "I'm not sure" and offers up to two picture guesses plus "Try again". It never shows a confident wrong answer when it isn't sure.
5. **Facts.** Explanations and fun facts were written for this project with the help of an AI assistant (Claude). Nutrition per serving comes from USDA FoodData Central (public domain), and every food records its USDA ID so anyone can check it.

## Designed for accessibility

Large buttons (at least 76 pt), one choice per screen, rounded high-contrast text, and colors checked against the WCAG 4.5:1 contrast standard. The app supports VoiceOver (results are announced instead of spoken twice) and the largest Dynamic Type text sizes (layouts stack and scroll instead of cutting text off), and it stays in light mode for readability. A grown-up settings panel, opened by holding a small gear button for 2 seconds, turns the voice on or off, offers a Slow voice speed for children who need more time, and hides or shows the nutrition tiles.

## Results

Tested on **250 photos** (5 per food, collected from openly licensed sources online), both as they are and made to look like iPhone shots (the food shrunk into the aiming square on a table-coloured background):

| Outcome | Original photos | Phone-style photos |
| --- | --- | --- |
| Correct food | 219 (**88%**) | 195 (**78%**) |
| "Not sure" (asks to try again) | 20 (8%) | 45 (18%) |
| Wrong food | 11 (**4%**) | 10 (**4%**) |

The phone-style test was added after the first iPhone trials said "not sure" too often: with the earlier rule it scored only 29% correct and 68% "not sure". Looking at a close-up of the aiming square fixed most of that (chapter 9). Earlier data-driven changes also helped: lowering the weight of broad labels (49 to 56 correct on a 60-photo subset) and replacing yogurt, which Vision recognized in 0 of 5 photos, with cookie (5 of 5). The thresholds lean careful because, for young children, "let's try again" is better than a wrong answer.

## Limits

- Only 50 foods, one food per photo. Mixed plates and packaged foods aren't supported.
- Weakest foods in the first test (chapter 7): egg (1 of 5, mostly halved eggs), mango, mushroom and oatmeal (2 of 5 each). Egg is still the weakest after the chapter 9 fix.
- Nutrition is for a typical serving, not the actual portion in the photo.
- Tested by the developer and in the simulator, not yet with children or teachers.
- It installs only on the developer's own iPhone (free Apple signing, renewed every 7 days). Wider sharing needs a paid Apple Developer account.

## What I'd do next

1. **Test with real users.** Short sessions with children, parents and special-education teachers to see which words, colors and steps work best.
2. **Train a custom model.** Use Create ML on our own labeled photos to fix weak foods and add more, such as yogurt, sandwiches and common lunch items.
3. **More languages.** Spanish first, for both the text and the voice.
4. **Parent and teacher mode.** Keep a simple log of the foods a child explored, with optional learning goals.
5. **Picture-symbol support.** Add AAC-style symbols for children who communicate with picture boards.
6. **Share it more widely.** With a lab Apple Developer account, distribute it through TestFlight to families and classrooms.

## Documentation

Every step, from planning and Mac setup to design, privacy permissions, data licenses, Git, signing and testing, is written up as a nine-chapter course for students with no computing background ([docs/README.md](README.md)).
