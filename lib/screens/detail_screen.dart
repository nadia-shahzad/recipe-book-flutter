import 'dart:async';

import 'package:flutter/material.dart';

import '../database/db_helper.dart';
import '../models/recipe.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'add_recipe_screen.dart';

/// Screen 4: Hero food photo banner, Edit & Delete actions, interactive Cooking Timer,
/// Servings Scaler, Ingredients, and Steps.
class DetailScreen extends StatefulWidget {
  final Recipe recipe;
  const DetailScreen({super.key, required this.recipe});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Recipe _recipe = widget.recipe;
  late int _servings = widget.recipe.servings;
  bool _added = false;

  // Cooking timer state
  Timer? _countdownTimer;
  late int _remainingSeconds = widget.recipe.minutes * 60;
  bool _timerRunning = false;

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _toggleTimer() {
    if (_timerRunning) {
      _countdownTimer?.cancel();
      setState(() => _timerRunning = false);
    } else {
      if (_remainingSeconds <= 0) {
        _remainingSeconds = _recipe.minutes * 60;
      }
      setState(() => _timerRunning = true);
      _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) return;
        if (_remainingSeconds > 1) {
          setState(() => _remainingSeconds--);
        } else {
          timer.cancel();
          setState(() {
            _remainingSeconds = 0;
            _timerRunning = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('⏰ Timer finished for ${_recipe.name}!')),
          );
        }
      });
    }
  }

  void _resetTimer() {
    _countdownTimer?.cancel();
    setState(() {
      _timerRunning = false;
      _remainingSeconds = _recipe.minutes * 60;
    });
  }

  String _formatClock(int totalSec) {
    final m = (totalSec ~/ 60).toString().padLeft(2, '0');
    final s = (totalSec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _toggleFav() async {
    await DbHelper.instance.toggleFavorite(_recipe);
    if (mounted) {
      setState(() {
        _recipe = _recipe.copyWith(isFavorite: !_recipe.isFavorite);
      });
    }
  }

  Future<void> _editRecipe() async {
    final updated = await Navigator.push<Recipe>(
      context,
      MaterialPageRoute(builder: (_) => AddRecipeScreen(existingRecipe: _recipe)),
    );
    if (updated != null && mounted) {
      setState(() {
        _recipe = updated;
        _servings = updated.servings;
        _countdownTimer?.cancel();
        _timerRunning = false;
        _remainingSeconds = updated.minutes * 60;
      });
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete recipe?'),
        content: Text('Remove "${_recipe.name}" permanently from your recipe book?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade600),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await DbHelper.instance.deleteRecipe(_recipe.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Recipe deleted')));
    Navigator.pop(context);
  }

  Future<void> _addToShoppingList() async {
    for (final ing in _recipe.ingredients) {
      await DbHelper.instance.addShoppingItem(ing.name);
    }
    if (!mounted) return;
    setState(() => _added = true);
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _added = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = _recipe;
    final factor = _servings / r.servings;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: [
                  Row(
                    children: [
                      RoundIconButton(
                        icon: Icons.arrow_back_rounded,
                        onTap: () => Navigator.pop(context),
                      ),
                      const Spacer(),
                      RoundIconButton(
                        icon: Icons.edit_outlined,
                        color: AppColors.ink,
                        onTap: _editRecipe,
                      ),
                      const SizedBox(width: 8),
                      RoundIconButton(
                        icon: r.isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: r.isFavorite ? AppColors.primary : AppColors.muted,
                        onTap: _toggleFav,
                      ),
                      const SizedBox(width: 8),
                      RoundIconButton(
                        icon: Icons.delete_outline_rounded,
                        color: Colors.red.shade600,
                        onTap: _confirmDelete,
                      ),
                    ],
                  ),
                  const SizedBox(height: Sp.md),

                  // Hero Real Food Photo Banner
                  RecipeImage(
                    imagePath: r.imagePath,
                    category: r.category,
                    width: double.infinity,
                    height: 190,
                    borderRadius: 18,
                  ),
                  const SizedBox(height: Sp.md),

                  CategoryTag(r.category),
                  const SizedBox(height: 6),
                  Text(r.name,
                      style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                          color: AppColors.ink)),
                  const SizedBox(height: Sp.md),

                  // 3 stat boxes
                  Row(
                    children: [
                      Expanded(child: StatCard(value: '${r.minutes}', label: 'minutes')),
                      const SizedBox(width: Sp.sm),
                      Expanded(child: StatCard(value: '$_servings', label: 'servings')),
                      const SizedBox(width: Sp.sm),
                      Expanded(
                          child: StatCard(
                              value: '${r.ingredients.length}', label: 'ingredients')),
                    ],
                  ),
                  const SizedBox(height: Sp.md),

                  // Interactive Cooking Timer Bar
                  AppCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: Row(
                      children: [
                        const Icon(Icons.timer_outlined, color: AppColors.primary, size: 22),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Cooking Timer',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.muted)),
                            Text(_formatClock(_remainingSeconds),
                                style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink)),
                          ],
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: _resetTimer,
                          icon: const Icon(Icons.refresh_rounded,
                              size: 20, color: AppColors.muted),
                          tooltip: 'Reset timer',
                        ),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor:
                                _timerRunning ? AppColors.ink : AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: _toggleTimer,
                          icon: Icon(
                              _timerRunning
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 18),
                          label: Text(_timerRunning ? 'Pause' : 'Start',
                              style: const TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Sp.md),

                  // Servings scaler
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.scaler,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Text('Servings',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink)),
                        const Spacer(),
                        ServingsStepper(
                          value: _servings,
                          onChanged: (v) => setState(() => _servings = v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Sp.md),

                  // Ingredients
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Ingredients', style: AppText.heading),
                        const SizedBox(height: Sp.sm),
                        ...r.ingredients.map(
                          (i) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 6),
                                  child: CircleAvatar(
                                      radius: 3, backgroundColor: AppColors.primary),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                    child: Text(i.display(factor), style: AppText.body)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Sp.md),

                  // Steps
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Steps', style: AppText.heading),
                        const SizedBox(height: Sp.sm),
                        ...List.generate(
                          r.steps.length,
                          (n) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 22,
                                  child: Text('${n + 1}.',
                                      style: AppText.body
                                          .copyWith(fontWeight: FontWeight.w800)),
                                ),
                                Expanded(child: Text(r.steps[n], style: AppText.body)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: PrimaryButton(
                label: _added
                    ? '\u2713 Added to shopping list!'
                    : 'Add ingredients to shopping list',
                onPressed: _addToShoppingList,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
