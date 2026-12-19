# Chapter 0: How this app was planned

**What you'll learn:** how an app goes from an idea to a plan, before anyone writes code.
**Time:** about 15 minutes of reading.

Most of the work that makes an app good happens before coding. This chapter shows the decisions behind Food Friend, so you can make the same kind of plan for your own app.

## 1. Start with who it's for

Food Friend is for **children with special needs**, often using it with a parent, teacher or therapist. That one sentence shaped almost every decision:

- Many users can't read much yet, so **everything is read out loud** and every word has a picture next to it.
- Some users have trouble with small movements, so **buttons are huge** (at least 72 points tall, compared with Apple's minimum of 44).
- Some users are sensitive to noise and motion, so the app is **calm**: no flashing, no timers, no scores, and animation turns off when the phone's Reduce Motion setting is on.
- A wrong answer can be upsetting, so when the app isn't sure it says **"Hmm, I'm not sure!"** instead of guessing.

> **Try it for your app:** write one sentence about who will use it. Then list three things about those people that should change how the app works.

## 2. Describe the app in one sentence

> Point the camera at a food, tap one button, and hear what it is, a fun fact, and its nutrition.

If you can't say what your app does in one sentence, it's probably trying to do too much. Food Friend does **one thing**.

## 3. Sketch the screens on paper

Before any code, the screens were sketched as boxes:

1. **Start:** a friendly picture and one "Let's look!" button.
2. **Camera:** the live picture, a frame saying "Put the food here", and one big "What is it?" button.
3. **Result:** the photo, the food's name, a short explanation, a fun fact, and nutrition as pictures.
4. **Not sure:** a gentle message, up to two guesses to pick from, and "Try again".

Each screen has **one main action**. A child never has to choose between many buttons.

## 4. Choose how to build it

There are three common ways to make a phone app:

| Way | What it is | Good for |
| --- | --- | --- |
| Native app | Built with the phone maker's own tools: Xcode and Swift for iPhone | Best camera, speed and accessibility; works offline |
| Web app | A website that works on phones | One version for every device; weaker camera and offline support |
| Cross-platform | One codebase that builds both iPhone and Android apps (for example React Native or Flutter) | Reaching both kinds of phones with one team |

Food Friend is a **native iPhone app**, because it relies on the camera, on-device image recognition and the iPhone's built-in accessibility features.

## 5. Decide where the "smarts" come from

The hardest part is recognizing a food from a photo. The plan was:

1. **Start with what's already there.** iPhones come with Apple's **Vision** classifier, which already recognizes about 1,300 kinds of things, including 275 foods and drinks. Food Friend uses it first, so it works without training anything.
2. **Pick foods it already knows.** The 50 foods in the app were chosen from Vision's list, aiming at foods kids see every day.
3. **Keep the photos on the phone.** Recognition runs on the iPhone itself. No photo of a child is ever sent anywhere.

## 6. Decide where the facts come from

Every word a child sees was written and checked by a person, not generated live. Nutrition numbers come from **USDA FoodData Central**, a free, public-domain government database. Each food in the app stores its USDA ID number, so anyone can check where its numbers came from (chapter 6).

## 7. Plan the work in small steps

The app was built in phases, each ending with something that runs on a phone:

| Phase | Result | Chapter |
| --- | --- | --- |
| Setup | Xcode installed, project downloaded | 1 |
| First app | A screen running on an iPhone | 2 |
| Camera | Live camera and taking a photo | 3 |
| Friendly screens | Result card, voice, accessibility | 4 |
| Seeing food | The app names the food | 5 |
| Food facts | Explanations and nutrition for 50 foods | 6 |
| Testing | Measuring how well it works | 7 |
| Putting it on your phone | Keeping the app installed, how app stores work | 8 |

Small steps mean you always have something working, and a mistake is easy to find because only a little changed.

**Next:** [Chapter 1: Setting up your Mac](01-setting-up-your-mac.md)
