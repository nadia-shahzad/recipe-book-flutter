import 'dart:convert';

class Ingredient {
  final String name;
  final double qty; // 0 = "to taste"
  final String unit;
  const Ingredient(this.name, this.qty, [this.unit = '']);

  String display(double factor) {
    if (qty == 0) return '$name (to taste)';
    final q = qty * factor;
    final qText = q == q.roundToDouble() ? q.round().toString() : q.toStringAsFixed(1);
    return unit.isEmpty ? '$qText $name' : '$qText $unit $name';
  }

  Map<String, dynamic> toJson() => {'name': name, 'qty': qty, 'unit': unit};

  factory Ingredient.fromJson(Map<String, dynamic> map) => Ingredient(
        map['name'] as String,
        (map['qty'] as num).toDouble(),
        (map['unit'] as String?) ?? '',
      );
}

class Recipe {
  final int id;
  final String name;
  final String category;
  final int minutes;
  final int servings;
  final List<Ingredient> ingredients;
  final List<String> steps;
  final String? imagePath; // http(s) URL or local device file path
  bool isFavorite;

  Recipe({
    required this.id,
    required this.name,
    required this.category,
    required this.minutes,
    required this.servings,
    required this.ingredients,
    required this.steps,
    this.imagePath,
    this.isFavorite = false,
  });

  Recipe copyWith({
    int? id,
    String? name,
    String? category,
    int? minutes,
    int? servings,
    List<Ingredient>? ingredients,
    List<String>? steps,
    String? imagePath,
    bool? isFavorite,
  }) {
    return Recipe(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      minutes: minutes ?? this.minutes,
      servings: servings ?? this.servings,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      imagePath: imagePath ?? this.imagePath,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toMap({bool includeId = true}) {
    final map = <String, dynamic>{
      'name': name,
      'category': category,
      'minutes': minutes,
      'servings': servings,
      'ingredients': jsonEncode(ingredients.map((e) => e.toJson()).toList()),
      'steps': jsonEncode(steps),
      'image_path': imagePath,
      'is_favorite': isFavorite ? 1 : 0,
    };
    if (includeId) map['id'] = id;
    return map;
  }

  factory Recipe.fromMap(Map<String, dynamic> map) {
    final rawIng = jsonDecode(map['ingredients'] as String) as List<dynamic>;
    final rawSteps = jsonDecode(map['steps'] as String) as List<dynamic>;
    return Recipe(
      id: map['id'] as int,
      name: map['name'] as String,
      category: map['category'] as String,
      minutes: map['minutes'] as int,
      servings: map['servings'] as int,
      ingredients: rawIng.map((e) => Ingredient.fromJson(e as Map<String, dynamic>)).toList(),
      steps: rawSteps.map((e) => e.toString()).toList(),
      imagePath: map['image_path'] as String?,
      isFavorite: (map['is_favorite'] as int? ?? 0) == 1,
    );
  }
}

class ShoppingItem {
  final int? id;
  final String name;
  bool done;

  ShoppingItem({this.id, required this.name, this.done = false});

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'done': done ? 1 : 0,
      };

  factory ShoppingItem.fromMap(Map<String, dynamic> map) => ShoppingItem(
        id: map['id'] as int?,
        name: map['name'] as String,
        done: (map['done'] as int? ?? 0) == 1,
      );
}
