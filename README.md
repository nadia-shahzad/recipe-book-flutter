# Recipe Book: "What Can I Cook?"

A Flutter Android app for **Mobile Application Development Lab (CS-314)** at UET Peshawar (5th Semester, Section D). It is an offline-first personal recipe manager and pantry helper that lets users store recipes, match ingredients they have at home, manage a shopping list, and add recipes either by typing or by scanning a photo.

## Features & Architecture
- **AI Feature & Smart Scanning:** On-device **Google ML Kit text recognition** (Latin script), `RecipeTextParser`, and `RecipeCleaner` (Smart Clean-up) to extract titles, servings, prep times, ingredients, and steps offline.
- **Local Persistence:** **SQLite (`sqflite`)** with database file `recipe_book_v2.db` (version 2) and tables `recipes`, `shopping_items`, and `user_prefs` (ingredients and steps stored as JSON text).
- **Reactive State:** `DbHelper` (`database/db_helper.dart`) manages data via `recipesNotifier` (`ValueNotifier`) with `ValueListenableBuilder` on screens.
- **Core Flows:** Recipe list with search/filters, ingredient matching ("What Can I Cook?"), recipe detail with servings and timer, add/edit with validation, favorites, shopping list, settings, and scan/save error handling.
- **API / Privacy Note:** Replaces earlier Gemini REST API plans with on-device processing, so no cloud backend, REST calls, or hardcoded API keys are required. If a build configuration ever uses `--dart-define=GEMINI_API_KEY=...`, pass it at runtime rather than committing it.

## How to Run
1. Install dependencies:
   ```bash
   flutter pub get