# Chapter 5: Teaching the app to see

**What you'll do:** learn what machine learning is in plain words, and how Food Friend uses the image classifier built into every iPhone to name a food.
**Time:** about 45 minutes.
**By the end:** you can point the app at a banana and hear "This is a banana!"

## What is machine learning?

Writing rules for recognizing a banana by hand is almost impossible: "yellow, curved, about this long…" fails as soon as the banana is green, cut up or in shadow. **Machine learning** works differently. You show a computer thousands of labeled examples ("this photo is a banana", "this one is an apple"), and it learns the patterns itself. The result is a **model**: a file that takes a new photo and gives back its best guesses, each with a **confidence** from 0 (no idea) to 1 (completely sure).

Training a good model takes a lot of photos and computing power. The good news: **Apple already did it.** Every iPhone includes a model in its **Vision** framework that recognizes about 1,300 kinds of things, including 275 foods and drinks. It runs on the phone itself, so it's fast and no photo ever leaves the device.

## Step 1: See what Vision knows

You can ask Vision for its full list of labels. On your Mac, open **Terminal** and run:

```bash
cat > /tmp/labels.swift <<'END'
import Vision
for label in try VNClassifyImageRequest().supportedIdentifiers() { print(label) }
END
swift /tmp/labels.swift | wc -l
```

The last command counts them (about 1,300). Remove `| wc -l` to see the whole list, which includes `apple`, `banana`, `broccoli`, `pizza` and many more. Food Friend's 50 foods were chosen from this list.

## Step 2: Ask Vision about a photo

Open `Recognition/FoodRecognizer.swift`. The part that talks to Vision is short:

```swift
let request = VNClassifyImageRequest()
let handler = VNImageRequestHandler(cgImage: cgImage, orientation: orientation)
try handler.perform([request])
let results = request.results   // a list of (label, confidence)
```

For a photo of a banana, the results might start like this:

| Label | Confidence |
| --- | --- |
| food | 0.97 |
| fruit | 0.95 |
| banana | 0.93 |
| produce | 0.80 |
| … | … |

Notice that Vision gives **several labels at once**, from general ("food") to specific ("banana"). That matters in Step 4.

> **What just happened?** `orientation` tells Vision which way up the phone was held. Without it, a sideways photo could confuse the model.

## Step 3: Turn labels into foods

Vision doesn't know about Food Friend's foods; it only knows its own labels. So each food in `foods.json` lists the Vision labels that mean it:

```json
{ "id": "egg", "visionLabels": ["egg", "fried_egg", "scrambled_eggs", "omelet", "yolk"] }
```

The recognizer goes through Vision's answers from most to least confident, keeps only labels that belong to one of the 50 foods, and makes a short list of matching foods.

## Step 4: Broad labels and ties

When testing, lemons kept showing up as oranges! The reason: Vision also says `citrus_fruit` with the **same** confidence as `lemon`, and `citrus_fruit` had been linked to orange. The same thing happened with `melon` (watermelons came out as cantaloupe) and `bread` (bagels came out as bread).

The fix: broad labels are listed separately as `genericLabels`, and they lose 0.1 confidence. A specific label like `lemon` now wins a tie, but a loaf of bread that only gets the label `bread` is still recognized. On a first set of 60 test photos, this one change raised correct answers from 82% to 93%.

> **What just happened?** This is how real machine-learning work goes: you test, look closely at the mistakes, find the pattern, and fix it. Chapter 7 shows how to measure the app on many photos.

## Step 5: Decide whether to answer

The recognizer then follows one simple rule (`decide` in `FoodRecognizer.swift`):

- If the best food's confidence is **0.3 or more**, the app is **sure** and shows that food.
- Otherwise it's **not sure**. It offers up to two foods that scored at least 0.05 as guesses, or none if nothing came close.

The 0.3 is called a **threshold**. A higher threshold means fewer wrong answers but more "not sure" screens; a lower one means the opposite. For young children, being wrong is worse than saying "let's try again", so the app leans careful.

> **Later update:** on a real iPhone this rule said "not sure" too often, because the food fills only part of the photo. Chapter 9 shows how the app now also looks at a close-up of the aiming square, and how the threshold changed to 0.4 with a "clear winner" rule.

## Step 6: Try it

1. Run the app on your iPhone.
2. Point it at real foods from your kitchen: a banana, an apple, an orange, bread.
3. Try hard cases too: a food in its packaging, two foods together, a food in dim light. Notice when it says "not sure".

## Tips for good results

- Fill the dashed frame with the food.
- Use good light and a plain background.
- One food at a time.

## Common problems

- **It always says "not sure".** Move closer and make sure the food fills the frame.
- **It names the wrong food.** Some foods look alike (a peach and an apricot). Note which ones; chapter 7 shows how to measure and improve this.
- **It's slow the first time.** The first photo loads the model into memory; later ones are faster.

**Next:** [Chapter 6: Adding food facts](06-adding-food-facts.md)
