#!/usr/bin/env python3
"""Combine the food text and the USDA nutrition numbers into the app's foods.json.

Run from the project folder:   python3 tools/build_foods.py

Inputs (both in data/):
  food_content.json  - names, kid-friendly explanations, fun facts, emoji, Vision labels
  nutrition.json     - numbers from USDA FoodData Central (SR Legacy), per serving
Output:
  FoodFriend/foods.json - the file the app reads
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
content = json.loads((ROOT / "data/food_content.json").read_text())
nutrition = json.loads((ROOT / "data/nutrition.json").read_text())

foods = []
problems = []
seen_labels = {}
for item in content:
    n = nutrition.get(item["id"])
    if n is None:
        problems.append(f"{item['id']}: no nutrition entry")
        continue
    for label in item["visionLabels"] + item.get("genericLabels", []):
        if label in seen_labels:
            problems.append(f"Vision label '{label}' used by both {seen_labels[label]} and {item['id']}")
        seen_labels[label] = item["id"]
    foods.append({
        **item,
        "genericLabels": item.get("genericLabels", []),
        "serving": n["serving"],
        "nutrition": {
            "calories": n["calories"],
            "carbs": n["carbs"],
            "protein": n["protein"],
            "fat": n["fat"],
            "fiber": n["fiber"],  # may be null when USDA has no value
        },
        "source": f"USDA FoodData Central, FDC ID {n['fdc_id']}: {n['description']}",
    })

if problems:
    print("Problems found:\n  " + "\n  ".join(problems))
    sys.exit(1)

out = ROOT / "FoodFriend/foods.json"
out.write_text(json.dumps(foods, indent=2, ensure_ascii=False) + "\n")
print(f"Wrote {len(foods)} foods to {out.relative_to(ROOT)}")
