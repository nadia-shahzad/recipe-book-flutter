import 'package:flutter/material.dart';

import '../database/db_helper.dart';
import '../models/recipe.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'detail_screen.dart';

/// Screen 5: "What can I cook?" using recipes loaded from SQLite.
class CookScreen extends StatefulWidget {
  const CookScreen({super.key});

  @override
  State<CookScreen> createState() => _CookScreenState();
}

class _CookScreenState extends State<CookScreen> {
  final _controller = TextEditingController();
  final List<String> _pantry = [];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final items = _controller.text
        .toLowerCase()
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty);
    setState(() {
      for (final i in items) {
        if (!_pantry.contains(i)) _pantry.add(i);
      }
    });
    _controller.clear();
  }

  bool _has(String ingredient) =>
      _pantry.any((p) => ingredient.contains(p) || p.contains(ingredient));

  List<({Recipe recipe, int percent, List<String> missing})> _computeMatches(List<Recipe> recipes) {
    final result = <({Recipe recipe, int percent, List<String> missing})>[];
    for (final r in recipes) {
      final names = r.ingredients.map((i) => i.name.toLowerCase()).toList();
      final matched = names.where(_has).length;
      final percent = (matched / names.length * 100).round();
      if (percent > 0) {
        result.add((
          recipe: r,
          percent: percent,
          missing: names.where((n) => !_has(n)).toList(),
        ));
      }
    }
    final order = {for (var i = 0; i < result.length; i++) result[i].recipe.id: i};
    result.sort((a, b) {
      final c = b.percent.compareTo(a.percent);
      return c != 0 ? c : order[a.recipe.id]!.compareTo(order[b.recipe.id]!);
    });
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<Recipe>>(
      valueListenable: DbHelper.instance.recipesNotifier,
      builder: (context, recipes, _) {
        final matches = _pantry.isEmpty
            ? <({Recipe recipe, int percent, List<String> missing})>[]
            : _computeMatches(recipes);

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          children: [
            const ScreenHeader(eyebrow: 'Pantry check', title: 'What can I cook?'),
            const SizedBox(height: Sp.lg),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ingredients you have',
                      style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.muted)),
                  const SizedBox(height: Sp.sm),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _controller,
                          hint: 'e.g. rice, chicken',
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _add(),
                        ),
                      ),
                      const SizedBox(width: Sp.sm),
                      InlineAddButton(onPressed: _add),
                    ],
                  ),
                  if (_pantry.isNotEmpty) ...[
                    const SizedBox(height: Sp.md),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _pantry
                          .map((p) => PantryChip(
                                label: p,
                                onRemove: () => setState(() => _pantry.remove(p)),
                              ))
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: Sp.lg),
            const Text('Best matches', style: AppText.heading),
            const SizedBox(height: Sp.md),
            if (_pantry.isEmpty)
              const EmptyState(
                art: Art.pantryJar,
                title: 'Add what you have',
                message: 'Type the ingredients in your kitchen and the app will '
                    'show which recipes you can cook.',
              )
            else if (matches.isEmpty)
              const AppCard(
                child: Center(
                  child: Text('No recipes matched those ingredients yet. '
                      'Try adding rice or chicken!',
                      textAlign: TextAlign.center, style: AppText.caption),
                ),
              )
            else
              ...matches.map(
                (m) => Padding(
                  padding: const EdgeInsets.only(bottom: Sp.sm),
                  child: MatchCard(
                    recipe: m.recipe,
                    percent: m.percent,
                    missing: m.missing,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => DetailScreen(recipe: m.recipe)),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
