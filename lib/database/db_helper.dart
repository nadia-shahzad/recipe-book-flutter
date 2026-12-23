import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../data/sample_recipes.dart';
import '../models/recipe.dart';
import '../services/cover_photo_store.dart';

class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();

  Database? _db;

  final ValueNotifier<List<Recipe>> recipesNotifier = ValueNotifier<List<Recipe>>([]);

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'recipe_book_v2.db');

    return openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE recipes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            category TEXT NOT NULL,
            minutes INTEGER NOT NULL,
            servings INTEGER NOT NULL,
            ingredients TEXT NOT NULL,
            steps TEXT NOT NULL,
            image_path TEXT,
            is_favorite INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE shopping_items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            done INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE user_prefs (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )
        ''');

        for (final r in sampleRecipes) {
          await db.insert('recipes', r.toMap(includeId: false));
        }
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Built-in recipes now use the photos bundled in assets/images/.
          for (final r in sampleRecipes) {
            await db.update('recipes', {'image_path': r.imagePath},
                where: 'name = ? AND image_path LIKE ?', whereArgs: [r.name, 'http%']);
          }
          // Banana Pancakes is a new built-in recipe: add it once.
          for (final r in sampleRecipes.where((r) => r.name == 'Banana Pancakes')) {
            final exists =
                await db.query('recipes', where: 'name = ?', whereArgs: [r.name], limit: 1);
            if (exists.isEmpty) await db.insert('recipes', r.toMap(includeId: false));
          }
        }
      },
    );
  }

  // ---------------- USER PROFILE ----------------
  Future<String?> getUserName() async {
    final db = await database;
    final rows = await db.query('user_prefs', where: 'key = ?', whereArgs: ['user_name']);
    if (rows.isEmpty) return null;
    return rows.first['value'] as String;
  }

  Future<void> saveUserName(String name) async {
    final db = await database;
    await db.insert(
      'user_prefs',
      {'key': 'user_name', 'value': name},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> clearUserName() async {
    final db = await database;
    await db.delete('user_prefs', where: 'key = ?', whereArgs: ['user_name']);
  }

  // ---------------- RECIPES ----------------
  Future<List<Recipe>> loadRecipes() async {
    final db = await database;
    final rows = await db.query('recipes', orderBy: 'id ASC');
    final list = rows.map(Recipe.fromMap).toList();
    recipesNotifier.value = list;
    return list;
  }

  Future<void> insertRecipe(Recipe recipe) async {
    final db = await database;
    await db.insert('recipes', recipe.toMap(includeId: false));
    await loadRecipes();
  }

  Future<void> updateRecipe(Recipe recipe) async {
    final db = await database;
    await db.update(
      'recipes',
      recipe.toMap(includeId: false),
      where: 'id = ?',
      whereArgs: [recipe.id],
    );
    await loadRecipes();
  }

  Future<void> toggleFavorite(Recipe recipe) async {
    final db = await database;
    final next = !recipe.isFavorite;
    await db.update(
      'recipes',
      {'is_favorite': next ? 1 : 0},
      where: 'id = ?',
      whereArgs: [recipe.id],
    );
    await loadRecipes();
  }

  Future<void> deleteRecipe(int id) async {
    final db = await database;
    final rows = await db.query('recipes',
        columns: ['image_path'], where: 'id = ?', whereArgs: [id], limit: 1);
    await db.delete('recipes', where: 'id = ?', whereArgs: [id]);
    if (rows.isNotEmpty) {
      await CoverPhotoStore.delete(rows.first['image_path'] as String?);
    }
    await loadRecipes();
  }

  // ---------------- SHOPPING LIST ----------------
  Future<List<ShoppingItem>> getShoppingItems() async {
    final db = await database;
    final rows = await db.query('shopping_items', orderBy: 'id ASC');
    return rows.map(ShoppingItem.fromMap).toList();
  }

  Future<void> addShoppingItem(String name) async {
    final db = await database;
    final existing = await db.query(
      'shopping_items',
      where: 'LOWER(name) = ?',
      whereArgs: [name.trim().toLowerCase()],
    );
    if (existing.isEmpty) {
      await db.insert('shopping_items', {'name': name.trim(), 'done': 0});
    }
  }

  Future<void> toggleShoppingItem(ShoppingItem item) async {
    if (item.id == null) return;
    final db = await database;
    await db.update(
      'shopping_items',
      {'done': item.done ? 0 : 1},
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<void> clearCheckedShoppingItems() async {
    final db = await database;
    await db.delete('shopping_items', where: 'done = 1');
  }
}
