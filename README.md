# Recipe Book: "What Can I Cook?"

A Flutter Android app for **Mobile Application Development Lab (CS-314)** at UET Peshawar (5th Semester, Section D). It is an offline-first personal recipe manager and pantry helper that lets users store recipes, match ingredients they have at home, manage a shopping list, and add recipes either by typing or by scanning a photo.

## Features & Architecture

- **AI Feature & Smart Scanning:** On-device **Google ML Kit text recognition** (Latin script), `RecipeTextParser`, and `RecipeCleaner` (Smart Clean-up) to extract titles, servings, prep times, ingredients, and steps offline.
- **Local Persistence:** SQLite (`sqflite`) with database file `recipe_book_v2.db` (version 2) and tables `recipes`, `shopping_items`, and `user_prefs` (ingredients and steps stored as JSON text).
- **Reactive State:** `DbHelper` (`database/db_helper.dart`) manages data via `recipesNotifier` (`ValueNotifier`) with `ValueListenableBuilder` on screens.
- **Core Flows:** Recipe list with search/filters, ingredient matching ("What Can I Cook?"), recipe detail with servings and timer, add/edit with validation, favorites, shopping list, settings, and scan/save error handling.
- **API / Privacy Note:** Replaces earlier Gemini REST API plans with on-device processing, so no cloud backend, REST calls, or hardcoded API keys are required. If a build configuration ever uses `--dart-define=GEMINI_API_KEY=...`, pass it at runtime rather than committing it.

## How to Run

1. Install dependencies:
   flutter pub get

2. Run the app on an Android emulator or connected physical device:
   flutter run

3. (Optional) Build a debug APK:
   flutter build apk --debug

## Team Members & Contributions

| Name | Roll No. | Role | Key Contributions |
| :--- | :--- | :--- | :--- |
| **Nadia Shahzad** | 24pwbcs1196 | Frontend & UI/UX | App theme (`app_theme.dart`), reusable widgets, screens (recipe list, detail, add/edit, favorites, shopping list, settings), navigation & layout |
| **Urooj Fatima** | 24pwbcs1219 | Backend & Database | SQLite setup (`sqflite`, `recipe_book_v2.db`), `DbHelper` (`database/db_helper.dart`), CRUD operations (`recipes`, `shopping_items`, `user_prefs`), reactive state (`ValueNotifier`) |
| **Muhammad Haris Khan** | 24pwbcs1200 | AI & Smart Scanning | On-device Google ML Kit text recognition (Latin script), `RecipeTextParser`, `RecipeCleaner` (Smart Clean-up), offline recipe extraction |
## Demo Videos

- **Demo Video 1 (App Walkthrough & AI Scan):** [Watch on Google Drive](https://drive.google.com/file/d/1YjCLyMP5ffIfEN0oB3k2W1FUbYwhuAIc/view?usp=sharing)
- **Demo Video 2:** [Watch on Google Drive](https://drive.google.com/file/d/1RQqfikZh-u2TKlvVmB4HD6q5sei8pgWp/view?usp=sharing)
