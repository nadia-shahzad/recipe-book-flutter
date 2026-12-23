import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'recipe_text_parser.dart';

/// Reads a recipe from a photo, fully offline.
///
/// The text reading is done by Google ML Kit's on-device text recognition (a
/// trained neural network bundled with the app: no internet, no API key).
/// The recognised text is then organised by [RecipeTextParser].
class RecipeScanResult {
  final String rawText;
  final ParsedRecipe recipe;
  const RecipeScanResult(this.rawText, this.recipe);
}

class RecipeScanner {
  /// Returns the text found in the image at [imagePath] (empty if none).
  static Future<String> readText(String imagePath) async {
    // Latin script covers English and other Latin-alphabet languages
    // (not Urdu / Arabic script).
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final result = await recognizer.processImage(InputImage.fromFilePath(imagePath));
      final buffer = StringBuffer();
      for (final block in result.blocks) {
        for (final line in block.lines) {
          buffer.writeln(line.text);
        }
      }
      return buffer.toString().trim();
    } finally {
      await recognizer.close();
    }
  }

  static Future<RecipeScanResult> scan(String imagePath) async {
    final text = await readText(imagePath);
    return RecipeScanResult(text, RecipeTextParser.parse(text));
  }
}
