import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// A standard [AppBar] recolored to the ALU navy/red brand gradient, used
/// on every bottom-nav tab's root screen so the brand color reads as a page
/// header rather than living only in the Home hero card.
class GradientAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GradientAppBar({super.key, required this.title, this.actions});

  final String title;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      foregroundColor: Colors.white,
      backgroundColor: AppColors.gradientStart,
      surfaceTintColor: AppColors.gradientStart,
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
