class CleanedRecipeResult {
  final String title;
  final String stepsText;
  final String? suggestedCategory;
  final int? suggestedMinutes;
  final List<String> improvements;

  const CleanedRecipeResult({
    required this.title,
    required this.stepsText,
    this.suggestedCategory,
    this.suggestedMinutes,
    required this.improvements,
  });
}

/// Rule-based text clean-up ("Smart Clean-up").
///
/// This is NOT a machine-learning model: it applies fixed rules to tidy the
/// title and steps, expand cooking abbreviations, split run-on instructions,
/// and guess a category / time from keywords. The real AI part of the app is
/// the on-device OCR in `recipe_scanner.dart`.
class RecipeCleaner {
  // Every pattern uses word boundaries so that, for example, "u" never
  // matches inside "cut" and "hr" never matches inside "three".
  static const Map<String, String> _abbrWords = {
    'tbsp': 'tablespoon',
    'tbsps': 'tablespoons',
    'tsp': 'teaspoon',
    'tsps': 'teaspoons',
    'temp': 'temperature',
    'med': 'medium',
    'approx': 'approximately',
  };
  static final RegExp _abbrPattern =
      RegExp(r'\b(tbsps?|tsps?|temp|med|approx)\b(\.)?', caseSensitive: false);
  static final RegExp _withSlash = RegExp(r'\bw/(?=\s)', caseSensitive: false);
  static final RegExp _loneU = RegExp(r'\bu\b', caseSensitive: false);

  // "15 min", "2 mins", "1 hr", "2 hrs" -> "15 minutes", "1 hour", "2 hours".
  static final RegExp _minutes =
      RegExp(r'(\d+(?:\.\d+)?)\s*(?:mins?|minutes?)\b', caseSensitive: false);
  static final RegExp _hours =
      RegExp(r'(\d+(?:\.\d+)?)\s*(?:hrs?|hours?)\b', caseSensitive: false);

  static const Map<String, List<String>> _categoryKeywords = {
    'Breakfast': ['egg', 'omelette', 'paratha', 'pancake', 'toast', 'breakfast', 'oat'],
    'Dessert': ['sugar', 'sweet', 'cake', 'kheer', 'pudding', 'chocolate', 'halwa', 'custard'],
    'Rice': ['biryani', 'pulao', 'risotto', 'fried rice', 'basmati', 'rice'],
    'Snack': ['chaat', 'sandwich', 'fries', 'pakora', 'samosa', 'burger', 'salad', 'wrap'],
    'Main Course': ['chicken', 'karahi', 'curry', 'pasta', 'beef', 'mutton', 'daal', 'dal', 'stew'],
  };

  static Future<CleanedRecipeResult> clean({
    required String rawTitle,
    required String rawSteps,
    required List<String> ingredientNames,
  }) async {
    final improvements = <String>[];

    // 1. Title: collapse spaces + Title Case.
    final cleanedTitle = _toTitleCase(rawTitle.trim().replaceAll(RegExp(r'\s+'), ' '));
    if (cleanedTitle.isNotEmpty && cleanedTitle != rawTitle.trim()) {
      improvements.add('Formatted recipe title to Title Case');
    }

    // 2. Steps.
    var working = rawSteps.trim();
    if (working.isNotEmpty) {
      working = working.replaceAllMapped(_minutes, (m) {
        final n = m.group(1)!;
        return '$n ${n == '1' ? 'minute' : 'minutes'}';
      });
      working = working.replaceAllMapped(_hours, (m) {
        final n = m.group(1)!;
        return '$n ${n == '1' ? 'hour' : 'hours'}';
      });
      working = working.replaceAllMapped(_abbrPattern, (m) {
        final replacement = _abbrWords[m.group(1)!.toLowerCase()]!;
        // Keep the dot only when it ends a sentence ("... 1 tsp. Add salt").
        final dotIsAbbreviation =
            m.group(2) != null && RegExp(r'^\s+[a-z\d]').hasMatch(m.input.substring(m.end));
        return m.group(2) != null && !dotIsAbbreviation ? '$replacement.' : replacement;
      });
      working = working.replaceAll(_withSlash, 'with').replaceAll(_loneU, 'you');

      // Split run-on clauses joined by "then", "after that", "next,", ";" or newlines.
      working = working.replaceAll(
        RegExp(r'\s*(?:,\s*then\b|\bthen\b|\bafter that\b|\bnext,|;|\n+)\s*',
            caseSensitive: false),
        '\n',
      );
      // Split sentences: a . ! or ? followed by a space (a decimal like 1.5 has no space).
      working = working.replaceAll(RegExp(r'(?<=[.!?])[ \t]+'), '\n');

      final lines = <String>[];
      for (var line in working.split('\n')) {
        // Remove step numbers ("1.", "2)", "Step 3:") and bullets, but never
        // a leading quantity such as "2 cups".
        line = line
            .replaceFirst(
                RegExp(r'^\s*(?:step\s*)?\d+(?:\s*[.):]|-)\s+', caseSensitive: false), '')
            .replaceFirst(RegExp(r'^\s*[•*\-–·]\s+'), '')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
        if (line.isEmpty) continue;
        line = line[0].toUpperCase() + line.substring(1);
        if (!RegExp(r'[.!?]$').hasMatch(line)) line = '$line.';
        lines.add(line);
      }

      final cleanedSteps = lines.join('\n');
      if (cleanedSteps != rawSteps.trim()) {
        improvements.add('Structured into ${lines.length} clear, punctuated steps');
      }
      working = cleanedSteps;
    }

    // 3. Category guess: whole-word (prefix) keyword matching.
    final corpus = '$cleanedTitle ${ingredientNames.join(' ')} $working'.toLowerCase();
    String? detectedCategory;
    var bestHits = 0;
    _categoryKeywords.forEach((cat, keywords) {
      final hits = keywords.where((k) => RegExp('\\b${RegExp.escape(k)}(?:s|es)?\\b').hasMatch(corpus)).length;
      if (hits > bestHits) {
        bestHits = hits;
        detectedCategory = cat;
      }
    });
    if (detectedCategory != null) {
      improvements.add('Suggested category: $detectedCategory');
    }

    // 4. Time estimate from durations written in the steps (+10 min prep buffer).
    int? estimatedMinutes;
    var total = 0.0;
    for (final m in RegExp(r'(\d+(?:\.\d+)?)\s*minutes?\b', caseSensitive: false)
        .allMatches(working)) {
      total += double.tryParse(m.group(1)!) ?? 0;
    }
    for (final m in RegExp(r'(\d+(?:\.\d+)?)\s*hours?\b', caseSensitive: false)
        .allMatches(working)) {
      total += (double.tryParse(m.group(1)!) ?? 0) * 60;
    }
    if (total > 0) {
      estimatedMinutes = total.round() + 10;
      improvements.add('Estimated total time: $estimatedMinutes mins');
    }

    if (improvements.isEmpty) {
      improvements.add('Recipe text is already clean and well-formatted');
    }

    return CleanedRecipeResult(
      title: cleanedTitle,
      stepsText: working,
      suggestedCategory: detectedCategory,
      suggestedMinutes: estimatedMinutes,
      improvements: improvements,
    );
  }

  static String _toTitleCase(String text) {
    if (text.isEmpty) return text;
    return text.split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }
}
