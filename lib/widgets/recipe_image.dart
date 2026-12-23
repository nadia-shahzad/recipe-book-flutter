import 'dart:io';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'svg_art.dart';

/// Displays a recipe cover photo, fully offline, from:
///  * the images bundled in the app (paths starting with "assets/"), which show
///    on every device the app is installed on, or
///  * a photo picked from the device gallery (local file path, this phone only).
/// When there is no photo (or the file is missing) it shows the category illustration.
class RecipeImage extends StatelessWidget {
  final String? imagePath;
  final String category;
  final double width;
  final double height;
  final double borderRadius;

  const RecipeImage({
    super.key,
    required this.imagePath,
    required this.category,
    this.width = 56,
    this.height = 56,
    this.borderRadius = 14,
  });

  static const List<String> _assetExtensions = ['.jpg', '.jpeg', '.png', '.webp'];
  static final RegExp _hasExtension = RegExp(r'\.(jpe?g|png|webp)$', caseSensitive: false);

  Widget _fallback() {
    return Container(
      width: width,
      height: height,
      color: AppColors.soft,
      alignment: Alignment.center,
      child: AppArt(
        artForCategory(category),
        size: (width < height ? width : height) * 0.85,
      ),
    );
  }

  /// Loads a bundled image. "assets/images/name" works with any of
  /// .jpg / .jpeg / .png / .webp; a path that already has an extension is used as is.
  Widget _assetImage(String path, int index) {
    if (_hasExtension.hasMatch(path)) {
      return Image.asset(path,
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallback());
    }
    if (index >= _assetExtensions.length) return _fallback();
    return Image.asset(
      '$path${_assetExtensions[index]}',
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _assetImage(path, index + 1),
    );
  }

  @override
  Widget build(BuildContext context) {
    final path = imagePath?.trim() ?? '';

    Widget content;
    if (path.isEmpty) {
      content = _fallback();
    } else if (path.startsWith('assets/')) {
      content = _assetImage(path, 0);
    } else {
      final file = File(path);
      if (file.existsSync()) {
        content = Image.file(
          file,
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallback(),
        );
      } else {
        content = _fallback();
      }
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(width: width, height: height, child: content),
    );
  }
}
