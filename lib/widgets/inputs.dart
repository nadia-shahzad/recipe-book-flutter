import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Text field used on all screens (white, thin border, orange when focused).
class AppTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String hint;
  final IconData? prefixIcon;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;

  const AppTextField({
    super.key,
    this.controller,
    required this.hint,
    this.prefixIcon,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
  });

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c, width: w),
        );
    return TextField(
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: textInputAction,
      style: const TextStyle(
          fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.ink),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13, color: AppColors.muted),
        errorText: errorText,
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        prefixIcon: prefixIcon == null
            ? null
            : Icon(prefixIcon, size: 19, color: AppColors.muted),
        enabledBorder: border(AppColors.line),
        border: border(AppColors.line),
        focusedBorder: border(AppColors.primary, 1.6),
        errorBorder: border(Colors.red.shade400),
        focusedErrorBorder: border(Colors.red.shade400, 1.6),
      ),
    );
  }
}

/// "- 4 +" control for the servings.
class ServingsStepper extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;
  const ServingsStepper({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData icon, Color color, VoidCallback? onTap) => InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(icon, size: 18, color: onTap == null ? AppColors.line : color),
          ),
        );
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          btn(Icons.remove_rounded, AppColors.muted,
              value > 1 ? () => onChanged(value - 1) : null),
          SizedBox(
            width: 28,
            child: Text('$value',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.ink)),
          ),
          btn(Icons.add_rounded, AppColors.primary,
              value < 16 ? () => onChanged(value + 1) : null),
        ],
      ),
    );
  }
}
