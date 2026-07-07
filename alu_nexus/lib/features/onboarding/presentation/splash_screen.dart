import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Placeholder entry screen for the Phase 2 scaffold.
///
/// Phase 3 replaces this with real onboarding + auth-state routing
/// (signed-in users skip straight to their role's home screen).
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.all(Radius.circular(18)),
                ),
                child: const Icon(Icons.rocket_launch_outlined, color: Colors.white, size: 30),
              ),
              const SizedBox(height: 16),
              Text('ALU Nexus', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                'Connecting ALU students with startups building on campus.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              Text(
                'Project scaffold — Phase 3 adds authentication.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
