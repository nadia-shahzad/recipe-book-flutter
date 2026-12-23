import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'svg_art.dart';

/// Small grey line + big title at the top of a tab.
class ScreenHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final Widget? trailing;

  const ScreenHeader({super.key, required this.eyebrow, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(eyebrow, style: AppText.eyebrow),
              const SizedBox(height: 2),
              Text(title, style: AppText.title),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// Round chef mascot (header avatar).
class ChefAvatar extends StatelessWidget {
  final double size;
  const ChefAvatar({super.key, this.size = 42});

  @override
  Widget build(BuildContext context) => AppArt(Art.chef, size: size);
}

/// Title row of a section ("Your recipes" + optional action text).
class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const SectionHeader({super.key, required this.title, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title, style: AppText.heading),
        const Spacer(),
        if (action != null)
          TextButton(
            style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                visualDensity: VisualDensity.compact),
            onPressed: onAction,
            child: Text(action!,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ),
      ],
    );
  }
}

/// Orange banner at the top of Home.
class HeroBanner extends StatelessWidget {
  final String subtitle;
  final VoidCallback onPressed;

  const HeroBanner({super.key, required this.subtitle, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        children: [
          Positioned(right: -16, top: -26, child: _bubble(96, 26)),
          Positioned(right: 8, bottom: -34, child: _bubble(80, 24, black: true)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("What's in your\nkitchen today?",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              height: 1.25,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(subtitle,
                          style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      const SizedBox(height: 12),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primary,
                          minimumSize: const Size(0, 38),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          shape: const StadiumBorder(),
                        ),
                        onPressed: onPressed,
                        child: const Text('What can I cook?',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                ),
                const AppArt(Art.pot, size: 84),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bubble(double size, int alpha, {bool black = false}) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: (black ? Colors.black : Colors.white).withAlpha(alpha),
        ),
      );
}

/// Bottom bar: Recipes / Cook / Shopping (pill behind the active icon).
class AppBottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const AppBottomNav({super.key, required this.index, required this.onTap});

  static const _items = [
    (Icons.menu_book_rounded, 'Recipes'),
    (Icons.local_fire_department_rounded, 'Cook'),
    (Icons.shopping_basket_rounded, 'Shopping'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: List.generate(_items.length, (i) {
              final on = i == index;
              return Expanded(
                child: InkWell(
                  onTap: () => onTap(i),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                        decoration: BoxDecoration(
                          color: on ? AppColors.soft : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(_items[i].$1,
                            size: 22, color: on ? AppColors.ink : AppColors.muted),
                      ),
                      const SizedBox(height: 2),
                      Text(_items[i].$2,
                          style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: on ? AppColors.ink : AppColors.muted)),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

/// Picture + title + text shown when a list has nothing to show.
class EmptyState extends StatelessWidget {
  final Art art;
  final String title;
  final String message;

  const EmptyState({super.key, required this.art, required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppArt(art, size: 110),
            const SizedBox(height: 16),
            Text(title, style: AppText.heading),
            const SizedBox(height: 6),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted)),
          ],
        ),
      ),
    );
  }
}
