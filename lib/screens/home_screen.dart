import 'package:flutter/material.dart';

import '../database/db_helper.dart';
import '../models/recipe.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'add_recipe_screen.dart';
import 'detail_screen.dart';
import 'settings_screen.dart';

/// Screen 3: loads recipes from local SQLite database, supports search, filters & favorites.
class HomeScreen extends StatefulWidget {
  final String userName;
  final VoidCallback onOpenCook;
  const HomeScreen({super.key, required this.userName, required this.onOpenCook});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _categories = ['All', 'Breakfast', 'Dessert', 'Main Course', 'Rice', 'Snack'];

  late String _userName = widget.userName;
  String _query = '';
  String _category = 'All';
  bool _favOnly = false;

  @override
  void initState() {
    super.initState();
    DbHelper.instance.loadRecipes();
  }

  List<Recipe> _filter(List<Recipe> recipes) {
    final q = _query.toLowerCase().trim();
    return recipes.where((r) {
      final textOk = q.isEmpty ||
          r.name.toLowerCase().contains(q) ||
          r.ingredients.any((i) => i.name.toLowerCase().contains(q));
      final catOk = _category == 'All' || r.category == _category;
      final favOk = !_favOnly || r.isFavorite;
      return textOk && catOk && favOk;
    }).toList();
  }

  Future<void> _openSettings() async {
    final newName = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => SettingsScreen(userName: _userName)),
    );
    if (newName != null) setState(() => _userName = newName);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<Recipe>>(
      valueListenable: DbHelper.instance.recipesNotifier,
      builder: (context, recipes, _) {
        final shown = _filter(recipes);
        final favCount = recipes.where((r) => r.isFavorite).length;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          children: [
            ScreenHeader(
              eyebrow: 'Welcome to Recipe Book',
              title: 'Hello, $_userName',
              trailing: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _openSettings,
                child: const ChefAvatar(size: 44),
              ),
            ),
            const SizedBox(height: Sp.lg),
            HeroBanner(
              subtitle: '${recipes.length} recipes • $favCount favorites',
              onPressed: widget.onOpenCook,
            ),
            const SizedBox(height: Sp.md),
            AppTextField(
              hint: 'Search by recipe or ingredient',
              prefixIcon: Icons.search_rounded,
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: Sp.md),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (_, i) => FilterChipButton(
                  label: _categories[i],
                  selected: _category == _categories[i],
                  onTap: () => setState(() => _category = _categories[i]),
                ),
              ),
            ),
            const SizedBox(height: Sp.md),
            OutlineAddButton(
              label: 'Add new recipe',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddRecipeScreen()),
              ),
            ),
            const SizedBox(height: Sp.sm),
            SectionHeader(
              title: 'Your recipes',
              action: _favOnly ? 'Show all' : 'Favorites only',
              onAction: () => setState(() => _favOnly = !_favOnly),
            ),
            if (shown.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: EmptyState(
                  art: Art.pantryJar,
                  title: 'No recipes found',
                  message: 'Try a different search or category.',
                ),
              )
            else
              ...shown.map(
                (r) => Padding(
                  padding: const EdgeInsets.only(bottom: Sp.sm),
                  child: RecipeCard(
                    recipe: r,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => DetailScreen(recipe: r)),
                    ),
                    onFavorite: () => DbHelper.instance.toggleFavorite(r),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
