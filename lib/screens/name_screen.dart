import 'package:flutter/material.dart';

import '../database/db_helper.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'main_shell.dart';

/// Screen 2: asks for the user's name, validates it, and saves it in SQLite.
class NameScreen extends StatefulWidget {
  const NameScreen({super.key});

  @override
  State<NameScreen> createState() => _NameScreenState();
}

class _NameScreenState extends State<NameScreen> {
  final _name = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Please enter your name');
      return;
    }
    await DbHelper.instance.saveUserName(name);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => MainShell(userName: name)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 112,
                      height: 112,
                      decoration: const BoxDecoration(
                          color: AppColors.soft, shape: BoxShape.circle),
                      child: const Center(child: AppArt(Art.chef, size: 96)),
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text('Welcome!', style: AppText.title),
                  const SizedBox(height: 4),
                  const Text('Tell us your name to get started.', style: AppText.eyebrow),
                  const SizedBox(height: 24),
                  const Text('Enter your name',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.label)),
                  const SizedBox(height: 6),
                  AppTextField(
                    controller: _name,
                    hint: 'Your name',
                    prefixIcon: Icons.person_outline_rounded,
                    errorText: _error,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) {
                      if (_error != null) setState(() => _error = null);
                    },
                    onSubmitted: (_) => _continue(),
                  ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: 'Continue',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: _continue,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
