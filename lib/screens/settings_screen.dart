import 'package:flutter/material.dart';

import '../database/db_helper.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'name_screen.dart';

/// Screen 8: profile and settings backed by SQLite user_prefs.
class SettingsScreen extends StatefulWidget {
  final String userName;
  const SettingsScreen({super.key, required this.userName});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _name = TextEditingController(text: widget.userName);
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    final name = _name.text.trim();
    if (name.length < 2) {
      setState(() => _error = 'The name must have at least 2 letters');
      return;
    }
    await DbHelper.instance.saveUserName(name);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Name updated')));
    Navigator.pop(context, name);
  }

  Future<void> _logOut() async {
    await DbHelper.instance.clearUserName();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const NameScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          children: [
            Row(
              children: [
                RoundIconButton(
                  icon: Icons.arrow_back_rounded,
                  onTap: () => Navigator.pop(context),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Profile', style: AppText.eyebrow),
                    Text('Settings', style: AppText.heading),
                  ],
                ),
              ],
            ),
            const SizedBox(height: Sp.lg),
            const Center(child: ChefAvatar(size: 96)),
            const SizedBox(height: Sp.lg),
            AppCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Chef Profile', style: AppText.heading),
                  const SizedBox(height: Sp.sm),
                  AppTextField(
                    controller: _name,
                    hint: 'Your name',
                    prefixIcon: Icons.person_rounded,
                    errorText: _error,
                    onChanged: (_) {
                      if (_error != null) setState(() => _error = null);
                    },
                  ),
                  const SizedBox(height: Sp.md),
                  PrimaryButton(label: 'Save Changes', onPressed: _saveName),
                ],
              ),
            ),
            const SizedBox(height: Sp.md),
            const AppCard(
              padding: EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('About', style: AppText.heading),
                  SizedBox(height: Sp.sm),
                  Text(
                    'Recipe Book: "What Can I Cook?" — Personal pantry & recipe manager.',
                    style: TextStyle(fontSize: 13, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Sp.lg),
            SizedBox(
              height: 50,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red.shade600,
                  side: BorderSide(color: Colors.red.shade300),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Log out', style: TextStyle(fontWeight: FontWeight.w700)),
                onPressed: _logOut,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
