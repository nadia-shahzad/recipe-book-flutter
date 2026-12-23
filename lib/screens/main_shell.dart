import 'package:flutter/material.dart';

import '../widgets/widgets.dart';
import 'cook_screen.dart';
import 'home_screen.dart';
import 'shopping_screen.dart';

/// Holds the 3 tabs (Recipes / Cook / Shopping) and the bottom bar.
/// IndexedStack keeps each tab's state (search text, filters) when switching.
class MainShell extends StatefulWidget {
  final String userName;
  const MainShell({super.key, required this.userName});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _tab,
          children: [
            HomeScreen(
              userName: widget.userName,
              onOpenCook: () => setState(() => _tab = 1),
            ),
            const CookScreen(),
            const ShoppingScreen(),
          ],
        ),
      ),
      bottomNavigationBar:
          AppBottomNav(index: _tab, onTap: (i) => setState(() => _tab = i)),
    );
  }
}
