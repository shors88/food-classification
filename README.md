# Food Friend

A simple, accessible iPhone app for children with special needs. Point the camera at a food, tap one big button, and Food Friend says what it is, shares a fun fact, and shows its calories, carbs, protein and fat as easy pictures. Everything is read aloud.

Built with Swift and SwiftUI. Recognition uses Apple's on-device Vision image classifier, so **photos never leave the phone**, and the app works offline.

## Beginner course

Every step of building this app, including the planning and setup and not just the code, is written up as a course for people with no computing background: **[start here](docs/README.md)**.

For the big picture, see **[the high-level app development process](docs/high-level-app-development-process.md)**: the whole project in 16 numbered steps.

**Project summary:** a one-page overview of the goal, the design, the accuracy results (88% correct, 4% wrong on 250 test photos; 78% correct on phone-style versions of them) and the limits is in [docs/PROJECT-SUMMARY.md](docs/PROJECT-SUMMARY.md).

## Run it

1. Install Xcode on a Mac ([chapter 1](docs/01-setting-up-your-mac.md)).
2. Open `FoodFriend.xcodeproj`, pick your Personal Team under Signing & Capabilities, choose your iPhone, and press Run ([chapter 2](docs/02-your-first-iphone-app.md)). A free Apple Account is enough; no paid developer account is needed.

## Foods it knows (50)

Apple, banana, orange, grapes, strawberries, blueberries, raspberries, watermelon, pineapple, mango, pear, peach, cherries, lemon, kiwi, avocado, coconut, cantaloupe, plum, tomato, carrot, broccoli, cucumber, corn, potato, lettuce, bell pepper, onion, mushroom, cauliflower, peas, pumpkin, celery, green beans, zucchini, bread, bagel, pancake, waffle, rice, pasta, cereal, oatmeal, egg, cheese, cookie, popcorn, pretzel, peanuts, pizza.

## Settings for grown-ups

Press and hold the gear button in the top corner of the start screen for 2 seconds to open Settings (a quick tap just shows a hint, so children don't get in by accident). There you can turn reading results out loud on or off, choose a Normal or Slow voice speed, and hide the nutrition tiles.

## What I'd do next

- Test with children, parents and special-education teachers.
- Train a custom model with Create ML to improve weak foods (egg, mango, mushroom, oatmeal) and add more, such as yogurt and sandwiches.
- Add Spanish and other languages, for both the text and the voice.
- Add a parent and teacher mode that logs the foods a child explored.
- Add picture symbols (AAC-style) for children who use picture boards.
- With a lab Apple Developer account, share it with families and classrooms through TestFlight.

## Project layout

| Path | What it is |
| --- | --- |
| `FoodFriend/` | The app's Swift code, screens and `foods.json` |
| `data/` | Food text (`food_content.json`) and USDA nutrition (`nutrition.json`) |
| `tools/build_foods.py` | Combines the data files into `FoodFriend/foods.json` |
| `tools/evaluate.swift` | Measures recognition accuracy on a folder of test photos |
| `docs/` | The beginner course |

## Data sources and credits

- Nutrition: [USDA FoodData Central](https://fdc.nal.usda.gov/), SR Legacy dataset (public domain, CC0). Each food lists its FDC ID.
- Image recognition: Apple Vision framework, built into iOS.
- Explanations and fun facts: written for this project with the help of an AI assistant (Claude).
- Test photos: 250 openly licensed photos (Creative Commons or public domain) from Wikimedia Commons and Flickr, used only for testing. They are not stored in this repository; a credits file listing each photo's source, author and license is kept with them ([chapter 7](docs/07-testing-your-app.md)).
- Code: written with Claude, an AI coding assistant, following my plan, decisions and testing. The process is described in [the high-level app development process](docs/high-level-app-development-process.md).
