# Chapter 6: Adding food facts

**What you'll do:** learn where Food Friend's explanations and nutrition numbers come from, and how to add or change a food.
**Time:** about 40 minutes.
**By the end:** you can add a new food to the app yourself.

## Where an app's information comes from

Every app that shows facts has to answer three questions: **Where does the information come from? Is it right? Are we allowed to use it?** For a children's app, these matter even more. Food Friend's answers:

- **Explanations and fun facts** were written for the app, at about a first-grade reading level, and checked by a person. They are not made up live by AI, so a child never sees something unchecked.
- **Nutrition numbers** come from **USDA FoodData Central**, the U.S. government's free nutrition database. Its data is **public domain** (no copyright), so anyone may use it. USDA asks that you credit it as the source, which the app does.

## Step 1: Look at the data files

Open the `data` folder in the project (in Finder, or in Xcode's Navigator if you add it):

| File | What's in it |
| --- | --- |
| `data/food_content.json` | For each food: name, emoji, callout sentence, explanation, fun fact, and Vision labels |
| `data/nutrition.json` | For each food: its USDA ID number, the USDA description, the serving size, and calories, carbs, protein, fat and fiber per serving |

These files are written in **JSON**, a simple text format of names and values. Here's one food's content:

```json
{
  "id": "tomato",
  "name": "Tomato",
  "callout": "This is a tomato!",
  "emoji": "🍅",
  "category": "vegetable",
  "visionLabels": ["tomato"],
  "explanation": "Tomatoes grow on vines and are full of juice. We eat them like a vegetable.",
  "funFact": "Tomatoes are really a fruit, because they have seeds inside."
}
```

## Step 2: How the nutrition numbers were made

1. USDA's **SR Legacy** dataset was downloaded as a spreadsheet (CSV) from [fdc.nal.usda.gov/download-datasets](https://fdc.nal.usda.gov/download-datasets). No account or key is needed.
2. Each food was matched to its USDA entry, like *"Tomatoes, red, ripe, raw, year round average"* (FDC ID 170457).
3. USDA lists nutrients **per 100 grams**. Each was converted to a typical serving. For a medium tomato (123 g): 18 calories per 100 g × 1.23 = 22 calories.

Every food keeps its **FDC ID**, so anyone can check a number by searching that ID on the FoodData Central website.

> **What just happened?** Keeping the source next to every number is a habit scientists use. If someone questions a number, you can show exactly where it came from.

## Step 3: Build the app's food file

The app reads one combined file, `FoodFriend/foods.json`. A small Python script joins the two data files into it and checks for mistakes:

```bash
python3 tools/build_foods.py
```

It prints `Wrote 50 foods to FoodFriend/foods.json`, or a list of problems, such as a food with no nutrition entry or a Vision label used by two foods. (Python comes with macOS's developer tools, which Xcode installs.)

## Step 4: How the app reads it

`Food/Food.swift` describes what a food looks like in Swift, matching the JSON fields. `Food/FoodLibrary.swift` loads the file when the app starts:

```swift
let data = try Data(contentsOf: url)
let foods = try JSONDecoder().decode([Food].self, from: data)
```

`JSONDecoder` turns the text into Swift `Food` values automatically, because the names in Swift match the names in the JSON.

## Step 5: Add your own food

Let's add **lime** as its own food (right now limes count as lemons).

1. In `data/food_content.json`, remove `"lime"` from lemon's `visionLabels`, then add a new entry:
    ```json
    {"id": "lime", "name": "Lime", "callout": "This is a lime!", "emoji": "🍋‍🟩", "category": "fruit",
     "visionLabels": ["lime"],
     "explanation": "Limes are small green fruits that grow on trees. They taste sour, like lemons.",
     "funFact": "Sailors used to eat limes on long trips to stay healthy."}
    ```
2. Look up "Limes, raw" on [FoodData Central](https://fdc.nal.usda.gov/), and add an entry to `data/nutrition.json` with its FDC ID and per-serving values (one lime is about 67 g).
3. Run `python3 tools/build_foods.py`.
4. Run the app and photograph a lime.

## Writing for children

Some rules used for every explanation:

- One or two short sentences. Common words only.
- Say what it is and where it comes from, then one interesting detail.
- Be kind and accurate. No "good" or "bad" foods.
- Read it out loud. If it sounds awkward spoken, rewrite it, because the app reads it aloud.

## Common problems

- **The app crashes when it starts after editing.** `foods.json` has a mistake, often a missing comma or quote. Run `python3 tools/build_foods.py` again and read the error.
- **A new food never shows up.** Check its Vision label is spelled exactly as in Vision's list (chapter 5, Step 1), for example `oranges`, not `orange`.

**Next:** [Chapter 7: Testing your app](07-testing-your-app.md)
