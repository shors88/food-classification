# Chapter 9: Making recognition work in real life

**What you'll learn:** why an app can score well on test photos and still struggle on a real phone, how to build a test that copies real conditions, and how a small change to *where the app looks* fixed it.
**Time:** about 30 minutes to read; about 10 minutes to run the tests yourself.

## The problem: good on paper, "not sure" on the phone

After chapter 7, Food Friend got 84% of the 250 test photos right. Then we tried it on a real iPhone in a real kitchen, and it said **"I'm not sure"** far too often. When it did guess, it sometimes offered foods that look nothing alike, like an orange and an egg.

The test said one thing and real life said another. When that happens, the first question to ask is: **how are my test photos different from real use?**

## Step 1: Find the difference

The test photos came from the internet. A photographer usually fills the whole picture with the food. A child using Food Friend does something else: they put the food inside the dashed **aiming square** on the camera screen, and the iPhone photo includes everything around it too: the table, a hand, the kitchen.

We worked out how big the aiming square is inside the actual photo. The camera takes a 3:4 photo, but the screen only shows the middle part of it, and the 290-point square covers only part of that. Put together, **the food fills only about 45% of the photo's width**. More than half of what Vision looks at is background.

Vision's classifier spreads its confidence over everything it sees: "table", "wood", "tableware" and so on. With the food so small, its score drops below 0.3, and the app says "not sure".

> **What just happened?** We found the cause by thinking about how the app is really used, not by changing numbers at random. Good testing starts with "what is different about real life?"

## Step 2: Build a test that looks like real life

We can't take 250 real kitchen photos in an afternoon, so we made the existing test photos *look* like phone shots. The new tool `tools/evaluate.swift --phone` shrinks each test photo into the aiming square of a 3:4 picture and fills the rest with a plain table colour (wood, grey counter, white table or dark table).

This is called a **simulation**: a pretend version of real conditions that you can test quickly and repeat exactly. It isn't perfect (a real kitchen is busier than a plain colour), but it copies the main problem: a small food in a big photo.

With the old rule, the phone-style photos scored:

| Result | Photos | Share |
| --- | --- | --- |
| Named the food correctly | 72 | 29% |
| Named the wrong food | 8 | 3% |
| Said "not sure" | 170 | 68% |

Now the test matched what we saw on the phone: mostly "not sure".

## Step 3: Save the raw scores so trying ideas is fast

Running Vision on hundreds of photos takes a few minutes every time. To try many ideas quickly, `tools/dump_scores.swift` runs Vision **once** and saves every score to a file (for each photo: the original, the phone-style version and a darker version, each looked at whole and cropped). Then we could test hundreds of different rules on that file in seconds, without running Vision again.

> **Tip:** this is a common trick in machine learning. Separate the slow part (running the model) from the fast part (deciding what to do with its answers), so you can experiment freely.

## Step 4: The fix: look where the child aimed

We tried many ideas: lower thresholds, different penalties for broad labels, and looking at several crops of the photo. The winner was simple:

1. **Look twice.** Vision looks at the whole photo, and then at a close-up of just the aiming square (with a small margin).
2. **Keep each food's best score** from the two looks. If the close-up is sure it's a banana, the background in the whole photo no longer drowns it out.
3. **Name a food** if it scores **0.4 or more**, or if it scores at least **0.1 and three times more than the next food**. The second part catches photos where Vision isn't very confident overall but has clearly picked one food.

Why raise the main threshold from 0.3 to 0.4? Looking twice gives every food two chances to score high, including wrong ones. A slightly higher bar keeps wrong answers as rare as before.

The code is `FoodRecognizer.swift` in the `Recognition` folder. The aiming-square position (`aimCenterY` and `aimSide`) matches the camera screen's layout, so if you move or resize the aiming square in `CameraScreen.swift`, update those numbers too.

## What changed, at a glance

| Setting | Before | After |
| --- | --- | --- |
| Where Vision looks | The whole photo, once | The whole photo **and** a close-up of the aiming square |
| How the two looks are combined | (only one look) | Each food keeps its **best** score from either look |
| Score needed to name a food | 0.3 | **0.4**, or **0.1 if it is 3 times the next food** ("clear winner") |
| Penalty for broad labels like "melon" | 0.1 | 0.1 (unchanged) |
| Score needed to be offered as a guess | 0.05 | 0.05 (unchanged) |
| Photo size Vision sees | Full size | Turned upright and shrunk to 1,024 pixels first, so the close-up lands where the child aimed |

## How it was tuned, step by step

Every idea was scored on the same 250 photos, both original and phone-style, using the saved scores file. The rule we followed: **more right answers is good, but not if wrong answers go up much**, because a wrong answer confuses a child more than "let's try again". (These numbers come from the scores file, so the "before" row differs by a few photos from `evaluate.swift`, which reads the photos at full size.)

| What we tried | Original: right / wrong / not sure | Phone-style: right / wrong / not sure | Verdict |
| --- | --- | --- | --- |
| Before (whole photo, 0.3) | 208 / 6 / 36 | 72 / 8 / 170 | Too many "not sure" on phone photos |
| Just lower the threshold to 0.2 | 216 / 10 / 24 | 83 / 11 / 156 | Barely helps phone photos |
| Lower it all the way to 0.1 | 223 / 13 / 14 | 103 / 24 / 123 | Wrong answers triple. Rejected |
| Add the "clear winner" rule only | 213 / 8 / 29 | 94 / 10 / 146 | Small help. The real problem is elsewhere |
| Look only at the aiming square | 191 / 14 / 45 | 195 / 9 / 46 | Great for phone photos, worse for close-ups |
| Whole photo + aiming square, threshold 0.3 | 216 / 10 / 24 | 188 / 14 / 48 | Big jump, but more wrong answers |
| Same, threshold 0.4, no clear-winner rule | 210 / 9 / 31 | 177 / 8 / 65 | Safe, but too careful |
| Whole photo + square + a medium crop | 217 / 12 / 21 | 194 / 16 / 40 | A third look adds wrong answers |
| Average the two looks instead of best | 208 / 6 / 36 | 180 / 7 / 63 | Careful but says "not sure" more |
| Broad-label penalty 0.05 or 0.15 | about the same | about the same | No effect; kept 0.1 |
| **Chosen: whole + square, best score, 0.4 or clear winner** | **219 / 11 / 20** | **195 / 10 / 45** | Best balance |

**What we learned:** the biggest win didn't come from fiddling with thresholds. Lowering the threshold alone barely helped phone photos and caused many more wrong answers. It came from fixing *what the model looks at*. Thresholds were then fine-tuned to keep wrong answers low.

**The orange-or-egg guesses:** when the food is small in the photo, Vision only sees "a round thing on a table", so it offers any round food. With the close-up, it sees the peel or the shell and can tell them apart. Egg is still the weakest food (5 of 15 test photos right), because Vision barely knows cooked eggs; a custom model trained on our own photos would be the next fix.

## Step 5: Measure again

Both tests, before and after, on the same 250 photos:

| Test | Rule | Correct | Wrong | Not sure |
| --- | --- | --- | --- | --- |
| Original photos | old (one look, 0.3) | 211 (84%) | 7 (3%) | 32 (13%) |
| Original photos | **new** | **219 (88%)** | 11 (4%) | **20 (8%)** |
| Phone-style photos | old | 72 (29%) | 8 (3%) | 170 (68%) |
| Phone-style photos | **new** | **195 (78%)** | 10 (4%) | **45 (18%)** |
| Phone-style, dim light | old | 62 (25%) | 6 (2%) | 182 (73%) |
| Phone-style, dim light | **new** | **186 (74%)** | 12 (5%) | **52 (21%)** |

(The "old" phone-style and dim numbers were worked out from the saved scores file, using the old rule; the others come from `evaluate.swift`.)

On phone-style photos, the app now names the right food **2.7 times as often**, and "not sure" dropped from about 7 in 10 photos to about 2 in 10. Wrong answers went up slightly, from about 3% to 4%. Most of the wrong answers are the same tricky photos as before: a mango that really does look like a potato, a raspberry called a strawberry, and a bowl of oatmeal covered in blueberries.

> **Be honest about limits.** The phone-style test is a simulation. The real proof is trying the app on real food with the real phone, which is what you should always do next.

## Try it yourself

From the project folder on your Mac:

```
swift tools/evaluate.swift ~/Projects/food-test-photos
swift tools/evaluate.swift ~/Projects/food-test-photos --phone
```

Then try the app on your iPhone with a few foods from your kitchen. Keep the food inside the dashed square and fill most of it.

## Common problems

- **It still says "not sure".** Move the phone closer so the food fills most of the dashed square, and make sure the light is good.
- **It names the wrong food when two foods are in the square.** The app expects one food at a time. Move the other food out of view.
- **You moved the aiming square and accuracy dropped.** Update `aimCenterY` and `aimSide` in `FoodRecognizer.swift` (and in `tools/evaluate.swift`) to match its new position.
