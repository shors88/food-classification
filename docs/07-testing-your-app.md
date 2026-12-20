# Chapter 7: Testing your app

**What you'll do:** measure how well Food Friend recognizes foods using a set of test photos, read the results, and check the app with real people.
**Time:** about 45 minutes.
**By the end:** you know how accurate the app is, which foods it struggles with, and why.

## Why test with numbers?

Trying the app on a few foods in your kitchen tells you it *works*. It doesn't tell you *how well*. To know that, you test it on many photos it has never seen and count the results. Scientists and app makers do the same thing, so they can say "it's right 82% of the time" instead of "it seems pretty good".

## Step 1: Gather test photos

Food Friend was tested on **250 photos: 5 of each of the 50 foods**. They were collected from Wikimedia Commons and Flickr, using only photos with open licenses (Creative Commons or public domain), and saved in one folder per food:

```
food-test-photos/
  apple/1.jpg … 5.jpg
  banana/1.jpg … 5.jpg
  …
  CREDITS.md
```

`CREDITS.md` lists every photo's source, author and license. Most Creative Commons licenses require you to **credit the photographer** whenever you share the photo, so keep that file with the photos.

> **Try it yourself:** you can also use your own photos. Take a few pictures of each food at home, in different light and from different angles, and put them in folders named after each food's id (from `foods.json`).

## Step 2: Run the test

The project includes a small test program, `tools/evaluate.swift`. It looks at every photo using **exactly the same rule as the app** (chapter 5) and counts the answers. In Terminal, from the project folder:

```bash
swift tools/evaluate.swift ~/Projects/food-test-photos
```

You can also try a different threshold by adding it at the end, for example `swift tools/evaluate.swift ~/Projects/food-test-photos 0.2`.

## Step 3: Read the results

Here are Food Friend's results on the 250 photos with the app's threshold of 0.3 (chapter 9 later improved these to 88% correct, and tested phone-style photos too):

| Result | Photos | Share |
| --- | --- | --- |
| Named the food correctly | 211 | 84% |
| Named the wrong food | 7 | 3% |
| Said "not sure" | 32 | 13% |

And for 23 of the 32 "not sure" photos, the right food was one of the guesses the app offers, so a child could still tap it.

**Foods it found every time (5 of 5):** banana, orange, avocado, carrot, bell pepper, strawberries, bread, pizza and many more.
**Foods it struggled with:** egg (1 of 5, mostly peeled or halved eggs), mango, mushroom and oatmeal (2 of 5 each). Yogurt scored 0 of 5 in the first run, which led to the change in Step 5.

The 7 wrong answers included a mango called a potato, a raspberry called a strawberry, and a peach called an apple, mostly look-alikes or photos with another food in view.

## Step 4: Choose the threshold

Changing the threshold trades one kind of mistake for another. (These three runs were made before yogurt was swapped for cookie, so the numbers are a little lower than the final ones above.)

| Threshold | Correct | Wrong | Not sure |
| --- | --- | --- | --- |
| 0.2 | 86% | 4% | 10% |
| **0.3 (used)** | **82%** | **3%** | **15%** |
| 0.4 | 79% | 2% | 18% |

At 0.2 the app gets 8 more right but 3 more wrong. For young children a wrong answer is worse than "let's try again", so Food Friend keeps 0.3.

## Step 5: Fix what the numbers show

Testing is only useful if you act on it:

- **Yogurt** scored at most 0.09 in Vision for any yogurt photo, so no threshold could fix it. The model simply doesn't recognize it well. Yogurt was **replaced with cookie**, which Vision recognized in 5 of 5 photos. That swap alone raised the overall score from 82% to 84%; it's a better food list, not a smarter model.
- **Lemons, watermelons and bagels** were being mixed up because of broad labels like "citrus fruit". That was fixed earlier (chapter 5) and raised accuracy a lot.
- **Egg** works for whole eggs and eggs in cups but not halved eggs. It stays in the app; the "not sure" screen handles the rest.

> **Be honest about limits.** Five photos per food is a small test. One unlucky photo changes a food's score by 20%. A bigger test (50 or more photos per food) would give more trustworthy numbers. Always say how you tested when you report a result.

## Step 6: Test with real people

Numbers don't tell you whether the app is *pleasant* to use. Watch someone use it without helping them, and note:

- Where do they hesitate or look confused?
- Can they find the button? Do they understand the result?
- Does the voice speak at a good speed?

If you test with children, get permission from a parent or teacher first, and never keep photos of the children.

## Step 7: Accessibility check

Repeat the checks from chapter 4: VoiceOver, the largest text size, and Xcode's Accessibility Inspector audit.

**Next:** [Chapter 8: Keeping the app on your iPhone, and how app stores work](08-keeping-the-app-on-your-iphone.md)
