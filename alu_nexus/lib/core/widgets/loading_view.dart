import 'package:flutter/material.dart';

/// Shared loading placeholder so every screen that watches an
/// AsyncValue.loading() shows the same thing instead of ad-hoc spinners.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}
