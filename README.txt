RECIPE BOOK: "WHAT CAN I COOK?" - UPGRADED WEEK 13 / FINAL PROJECT
100% Code-Driven Upgrades:
1. Real Food Photography (RecipeImage widget):
   - Pre-loaded recipes display real high-resolution food photography via Image.network with automatic offline fallback to built-in SVG illustrations.
   - Custom recipes can pick real photos from the device gallery using image_picker (stored as local file paths in SQLite).
2. Scan a Recipe from a Photo (real on-device AI, works offline):
   - On the Add / Edit Recipe screen tap "Scan recipe", then take a photo or pick one from the gallery
     (a cookbook page, handwritten card or screenshot that has WORDS on it).
   - Google ML Kit text recognition (a trained neural network bundled in the app, no internet, no API key)
     reads the text. lib/services/recipe_scanner.dart
   - lib/services/recipe_text_parser.dart (ordinary rule-based code) splits the text into title, servings,
     time, ingredients (quantity / unit / name) and steps, and fills in the form. Review it, then Save.
   - Limits: English / Latin script only (no Urdu), handwriting can be misread, a photo of just a dish
     (no text) cannot produce a recipe. A "Show recognised text" box lets you check what was read.
3. Smart Clean-up (rule-based, NOT a machine-learning model) - lib/services/recipe_cleaner.dart:
   - Formats the title, expands abbreviations (tsp, tbsp, min, hr ...), splits run-on steps into numbered-free
     lines, and suggests a category and prep time from keywords. Runs automatically after a scan.
   - Be honest in a course/portfolio: the AI model is the OCR; the clean-up is regular programming.
4. Full SQLite Persistence (lib/database/db_helper.dart):
   - Stores recipes (including imageUrl / imagePath), favorites, shopping list items, and Chef Profile name across app restarts.
5. Edit Recipe, Delete Confirmation & Interactive Cooking Timer:
   - Edit button on Recipe Detail opens the pre-filled form and updates SQLite.
   - Delete button asks for confirmation before deleting.
   - Built-in Cooking Timer countdown bar on Recipe Detail based on recipe prep minutes.

HOW TO RUN:
 1. Open terminal inside RecipeBook_Week13_Upgraded (where pubspec.yaml and lib/ are).
 2. flutter create --platforms=android .
 3. Delete test/widget_test.dart if created.
 4. flutter pub get
 5. flutter run
    (The first build after adding ML Kit is slow and the app gets a few MB bigger: this is normal.)
    Android minSdk must be 21 or higher (the Flutter default is fine). To test the scan on an emulator,
    drag a recipe image onto the emulator so it appears in the gallery, then choose "Choose a photo from gallery".
 6. Optional: flutter test (checks the text parser and clean-up).
