import 'dart:async';

import 'package:flutter/material.dart';

import '../database/db_helper.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'main_shell.dart';
import 'name_screen.dart';

/// Screen 1: logo for 2 seconds, then opens Home if a name is saved in SQLite,
/// otherwise opens NameScreen.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), _next);
  }

  Future<void> _next() async {
    final savedName = await DbHelper.instance.getUserName();
    if (!mounted) return;
    if (savedName != null && savedName.trim().isNotEmpty) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => MainShell(userName: savedName)),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const NameScreen()),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          Positioned(top: -50, right: -50, child: _circle(170, Colors.white.withAlpha(14))),
          Positioned(bottom: -70, left: -50, child: _circle(200, Colors.black.withAlpha(26))),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withAlpha(50),
                          blurRadius: 24,
                          offset: const Offset(0, 10)),
                    ],
                  ),
                  child: const Center(child: AppArt(Art.chef, size: 96)),
                ),
                const SizedBox(height: 22),
                const Text('Recipe Book',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        letterSpacing: -0.5,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha(38),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text('What can I cook?',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _circle(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      );
}
