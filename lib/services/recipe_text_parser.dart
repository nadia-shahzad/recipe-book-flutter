/// Turns the raw text read from a photo (by OCR) into recipe fields.
///
/// This is plain rule-based parsing (headings, quantities, units). The AI part
/// of the scan feature is the OCR model in `recipe_scanner.dart`; this file
/// just organises its output. It is pure Dart so it can be unit-tested.
class ParsedIngredient {
  final String name;
  final double qty; // 0 = "to taste" / no amount found
  final String unit;
  const ParsedIngredient(this.name, this.qty, this.unit);
}

class ParsedRecipe {
  final String title;
  final List<ParsedIngredient> ingredients;
  final List<String> steps;
  final int? minutes;
  final int? servings;

  const ParsedRecipe({
    required this.title,
    required this.ingredients,
    required this.steps,
    this.minutes,
    this.servings,
  });

  bool get isEmpty => title.isEmpty && ingredients.isEmpty && steps.isEmpty;
}

enum _Section { none, ingredients, steps }

class RecipeTextParser {
  static final RegExp _ingredientHeading = RegExp(
      r"^(?:ingredients?|what you.?ll need|you.?ll need|you will need)\s*[:\-]?$",
      caseSensitive: false);
  static final RegExp _methodHeading = RegExp(
      r'^(?:method|directions?|instructions?|steps?|preparation|procedure|how to (?:make|cook|prepare)(?: it)?)\s*[:\-]?$',
      caseSensitive: false);

  static final RegExp _servingsLead = RegExp(
      r'^(?:serves|servings?|makes|yields?|portions?)\s*[:\-]?\s*(\d+)',
      caseSensitive: false);
  static final RegExp _servingsTrail = RegExp(
      r'^(\d+)\s*(?:servings?|portions?|persons?|people)\b',
      caseSensitive: false);
  static final RegExp _timeLine = RegExp(
      r'^(prep(?:aration)?|cook(?:ing)?|total|ready in)(?:\s*time)?\s*[:\-]?\s*\d',
      caseSensitive: false);

  // "Makes 4 servings | Total time: 25 minutes": time written inside a servings line.
  static final RegExp _timeInline = RegExp(
      r'(prep(?:aration)?|cook(?:ing)?|total)\s*time\s*[:\-]?\s*(\d[^|;•]*)',
      caseSensitive: false);

  // "1.", "2)", "3:", "Step 4:", "5- " ... but never "1.5 kg", "2 cups" or "2 - 3 cups".
  static final RegExp _stepNumber = RegExp(
      r'^\s*(?:step\s*)?\d+(?:\s*(?:\.(?!\d)|\)|:)|-\s)\s*',
      caseSensitive: false);
  static final RegExp _quantityLead = RegExp(r'^(?:\d|[½¼¾⅓⅔⅛⅜⅝⅞])');

  static final RegExp _quantity = RegExp(
      r'^(\d+\s+\d+/\d+|\d+/\d+|\d+(?:[.,]\d+)?)(?:\s*(?:-|–|to)\s*\d+(?:[.,]\d+)?(?:/\d+)?)?\s*');
  static final RegExp _unit = RegExp(
      r'^(tablespoons?|tbsps?|tbs|teaspoons?|tsps?|cups?|kilograms?|kgs?|grams?|gms?|g|'
      r'milliliters?|millilitres?|mls?|liters?|litres?|l|ounces?|oz|pounds?|lbs?|'
      r'pinch(?:es)?|dash(?:es)?|cloves?|pieces?|pcs?|slices?|cans?|tins?|bunch(?:es)?|'
      r'sprigs?|handfuls?|glass(?:es)?|packets?|sticks?|stalks?|heads?|leaves|leaf|pods?|'
      r'small|medium|large)\b\.?\s*',
      caseSensitive: false);

  static const Map<String, String> _unicodeFractions = {
    '½': '1/2',
    '¼': '1/4',
    '¾': '3/4',
    '⅓': '1/3',
    '⅔': '2/3',
    '⅛': '1/8',
    '⅜': '3/8',
    '⅝': '5/8',
    '⅞': '7/8',
  };

  static const Set<String> _cookingVerbs = {
    'add', 'boil', 'mix', 'heat', 'cook', 'bake', 'fry', 'stir', 'cut', 'chop',
    'peel', 'serve', 'pour', 'wash', 'soak', 'grind', 'blend', 'whisk', 'knead',
    'roll', 'simmer', 'preheat', 'place', 'put', 'keep', 'take', 'bring',
    'combine', 'sprinkle', 'garnish', 'drain', 'season', 'marinate', 'rest',
    'cover', 'let', 'remove', 'transfer', 'toss', 'fold', 'spread', 'grill',
    'steam', 'rinse', 'slice', 'dice', 'grate', 'mash', 'saute', 'sauté',
  };

  static ParsedRecipe parse(String rawText) {
    final lines = _prepareLines(rawText);
    final hasHeadings =
        lines.any((l) => _ingredientHeading.hasMatch(l) || _methodHeading.hasMatch(l));

    var section = _Section.none;
    var title = '';
    var stepsStarted = false;
    final ingredientLines = <String>[];
    final stepLines = <String>[];
    int? servings;
    int? prep;
    int? cook;
    int? total;

    void recordTime(String kindText, int? mins) {
      if (mins == null) return;
      final kind = kindText.toLowerCase();
      if (kind.startsWith('prep')) {
        prep ??= mins;
      } else if (kind.startsWith('cook')) {
        cook ??= mins;
      } else {
        total ??= mins;
      }
    }

    for (final line in lines) {
      if (_ingredientHeading.hasMatch(line)) {
        section = _Section.ingredients;
        continue;
      }
      if (_methodHeading.hasMatch(line)) {
        section = _Section.steps;
        continue;
      }

      final sv = _servingsLead.firstMatch(line) ?? _servingsTrail.firstMatch(line);
      if (sv != null) {
        servings ??= int.tryParse(sv.group(1)!);
        final inline = _timeInline.firstMatch(line);
        if (inline != null) recordTime(inline.group(1)!, _minutesIn(inline.group(2)!));
        continue;
      }
      final tm = _timeLine.firstMatch(line);
      if (tm != null) {
        recordTime(tm.group(1)!, _minutesIn(line));
        continue;
      }

      // Sub-headings such as "For the sauce:" carry no recipe data.
      if (line.endsWith(':') && line.split(' ').length <= 5) continue;

      if (section == _Section.ingredients) {
        if (ingredientLines.isNotEmpty && _stepNumber.hasMatch(line)) {
          section = _Section.steps; // method started without a heading
          stepLines.add(line);
        } else {
          ingredientLines.add(line);
        }
      } else if (section == _Section.steps) {
        stepLines.add(line);
      } else if (hasHeadings) {
        // Text before the first heading: the title, or ingredients when the
        // page has a method heading but no ingredients heading.
        if (title.isEmpty && _looksLikeTitle(line)) {
          title = _cleanTitle(line);
        } else if (_looksLikeIngredient(line)) {
          ingredientLines.add(line);
        }
      } else {
        // No headings at all: classify line by line.
        if (title.isEmpty &&
            !stepsStarted &&
            ingredientLines.isEmpty &&
            _looksLikeTitle(line)) {
          title = _cleanTitle(line);
        } else if (!stepsStarted &&
            (_looksLikeIngredient(line) || _looksLikeShortName(line))) {
          ingredientLines.add(line);
        } else {
          stepsStarted = true;
          stepLines.add(line);
        }
      }
    }

    final ingredients =
        ingredientLines.map(_parseIngredient).whereType<ParsedIngredient>().toList();
    final steps = _mergeSteps(stepLines);
    final minutes = total ?? ((prep != null || cook != null) ? (prep ?? 0) + (cook ?? 0) : null);

    return ParsedRecipe(
      title: title,
      ingredients: ingredients,
      steps: steps,
      minutes: minutes,
      servings: servings,
    );
  }

  // ---------------------------------------------------------------- lines

  static List<String> _prepareLines(String rawText) {
    final result = <String>[];
    for (final raw in rawText.split(RegExp(r'\r?\n'))) {
      var line = raw.replaceAll(' ', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
      line = line
          .replaceFirst(RegExp(r'^[•●▪■◦·*]+\s*'), '')
          .replaceFirst(RegExp(r'^[-–—]\s+'), '')
          .trim();
      if (!RegExp(r'[A-Za-z0-9½¼¾⅓⅔⅛⅜⅝⅞]').hasMatch(line)) continue; // rules, page marks
      result.add(line);
    }
    return result;
  }

  static bool _looksLikeTitle(String line) {
    if (_quantityLead.hasMatch(line) || _stepNumber.hasMatch(line)) return false;
    if (!RegExp(r'[A-Za-z]{2,}').hasMatch(line)) return false;
    if (line.length > 70 || line.endsWith('.')) return false;
    return line.split(' ').length <= 9;
  }

  static String _cleanTitle(String line) =>
      line.replaceAll(RegExp(r'''^["'*_\s]+|["'*_:\s]+$'''), '').trim();

  static bool _looksLikeIngredient(String line) {
    if (_quantityLead.hasMatch(line) && !_stepNumber.hasMatch(line) && line.length <= 70) {
      return true;
    }
    return RegExp(r'\b(?:to taste|as needed)\s*$', caseSensitive: false).hasMatch(line) ||
        RegExp(r'^(?:a\s+)?(?:pinch|dash|handful|sprig|bunch)\b', caseSensitive: false)
            .hasMatch(line);
  }

  /// A short line with no digits and no cooking verb ("salt", "green chili").
  static bool _looksLikeShortName(String line) {
    final words = line.split(' ');
    if (words.length > 3 || line.endsWith('.') || RegExp(r'\d').hasMatch(line)) return false;
    return !_cookingVerbs.contains(words.first.toLowerCase());
  }

  // ---------------------------------------------------------------- time

  static int? _minutesIn(String line) {
    final h = RegExp(r'(\d+(?:\.\d+)?)\s*(?:hours?|hrs?|h)\b', caseSensitive: false)
        .firstMatch(line);
    final m = RegExp(r'(\d+)\s*(?:minutes?|mins?|m)\b', caseSensitive: false).firstMatch(line);
    if (h == null && m == null) {
      final n = RegExp(r'\d+').firstMatch(line);
      return n == null ? null : int.tryParse(n.group(0)!);
    }
    final hours = h == null ? 0.0 : double.tryParse(h.group(1)!) ?? 0;
    final mins = m == null ? 0 : int.tryParse(m.group(1)!) ?? 0;
    return (hours * 60).round() + mins;
  }

  // --------------------------------------------------------------- steps

  static List<String> _mergeSteps(List<String> lines) {
    final steps = <String>[];
    for (final raw in lines) {
      final numbered = _stepNumber.hasMatch(raw);
      final text = raw.replaceFirst(_stepNumber, '').trim();
      if (text.isEmpty) continue;
      // A long line that stops mid-sentence followed by a lowercase line is
      // just a wrapped line of the same step.
      final wrapped = steps.isNotEmpty &&
          !numbered &&
          steps.last.length >= 20 &&
          !RegExp(r'[.!?:]$').hasMatch(steps.last) &&
          RegExp(r'^[a-z]').hasMatch(text);
      if (wrapped) {
        steps[steps.length - 1] = '${steps.last} $text';
      } else {
        steps.add(text);
      }
    }
    return steps;
  }

  // --------------------------------------------------------- ingredients

  static String _normalizeFractions(String s) {
    var out = s;
    for (final e in _unicodeFractions.entries) {
      out = out.replaceAll(e.key, ' ${e.value} ');
    }
    return out.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static double _toNumber(String s) {
    final text = s.trim();
    if (text.contains('/')) {
      var total = 0.0;
      for (final part in text.split(RegExp(r'\s+'))) {
        if (part.contains('/')) {
          final f = part.split('/');
          final a = double.tryParse(f[0]) ?? 0;
          final b = double.tryParse(f[1]) ?? 0;
          if (b != 0) total += a / b;
        } else {
          total += double.tryParse(part) ?? 0;
        }
      }
      return total;
    }
    return double.tryParse(text.replaceAll(',', '.')) ?? 0;
  }

  static String _canonicalUnit(String raw, double qty) {
    final u = raw.toLowerCase();
    if (RegExp(r'^(?:tablespoons?|tbsps?|tbs)$').hasMatch(u)) return 'tbsp';
    if (RegExp(r'^(?:teaspoons?|tsps?)$').hasMatch(u)) return 'tsp';
    if (RegExp(r'^cups?$').hasMatch(u)) return qty > 1 ? 'cups' : 'cup';
    if (RegExp(r'^(?:kilograms?|kgs?)$').hasMatch(u)) return 'kg';
    if (RegExp(r'^(?:grams?|gms?|g)$').hasMatch(u)) return 'g';
    if (RegExp(r'^(?:milliliters?|millilitres?|mls?)$').hasMatch(u)) return 'ml';
    if (RegExp(r'^(?:liters?|litres?|l)$').hasMatch(u)) return 'l';
    if (RegExp(r'^(?:ounces?|oz)$').hasMatch(u)) return 'oz';
    if (RegExp(r'^(?:pounds?|lbs?)$').hasMatch(u)) return 'lb';
    return u;
  }

  static ParsedIngredient? _parseIngredient(String raw) {
    var line = _normalizeFractions(raw)
        .replaceAll(RegExp(r'\([^)]*\)'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (line.isEmpty) return null;

    var qty = 0.0;
    final q = _quantity.firstMatch(line);
    if (q != null) {
      qty = _toNumber(q.group(1)!);
      line = line.substring(q.end).trim();
    }

    var unit = '';
    final u = _unit.firstMatch(line);
    if (u != null) {
      unit = _canonicalUnit(u.group(1)!, qty);
      line = line.substring(u.end).trim();
    }

    line = line
        .replaceFirst(RegExp(r'^of\s+', caseSensitive: false), '')
        .replaceAll(
            RegExp(r'\b(?:to taste|as needed|as required|for garnish|for serving|for frying)\b',
                caseSensitive: false),
            '')
        .trim();

    // "onion, finely chopped": keep the note as the unit when there is no real one.
    var note = '';
    final comma = line.indexOf(',');
    if (comma >= 0) {
      note = line.substring(comma + 1).trim();
      line = line.substring(0, comma).trim();
    }
    final edge = RegExp(r'^[\s,.;:\-]+|[\s,.;:\-]+$');
    line = line.replaceAll(edge, '').replaceAll(RegExp(r'\s+'), ' ');
    note = note.replaceAll(edge, '').toLowerCase();

    if (!RegExp(r'[A-Za-z]{2,}').hasMatch(line)) return null;
    if (unit.isEmpty && note.isNotEmpty && note.length <= 25) unit = note;

    return ParsedIngredient(line.toLowerCase(), double.parse(qty.toStringAsFixed(2)), unit);
  }
}
