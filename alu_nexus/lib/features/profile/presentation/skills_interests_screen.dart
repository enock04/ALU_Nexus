import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../auth/application/auth_providers.dart';
import '../application/profile_providers.dart';

class SkillsInterestsScreen extends ConsumerStatefulWidget {
  const SkillsInterestsScreen({super.key});

  @override
  ConsumerState<SkillsInterestsScreen> createState() => _SkillsInterestsScreenState();
}

class _SkillsInterestsScreenState extends ConsumerState<SkillsInterestsScreen> {
  final _skillsController = TextEditingController();
  final _interestsController = TextEditingController();
  bool _initialized = false;

  @override
  void dispose() {
    _skillsController.dispose();
    _interestsController.dispose();
    super.dispose();
  }

  List<String> _parse(String text) => text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

  Future<void> _save(String currentName) async {
    await ref.read(profileControllerProvider.notifier).updateProfile(
          name: currentName,
          skills: _parse(_skillsController.text),
          interests: _parse(_interestsController.text),
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProfileProvider);
    final saveState = ref.watch(profileControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Skills & interests')),
      body: userAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(message: error.toString()),
        data: (user) {
          if (user == null) return const LoadingView();
          if (!_initialized) {
            _skillsController.text = user.skills.join(', ');
            _interestsController.text = user.interests.join(', ');
            _initialized = true;
          }

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _skillsController,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Skills (comma-separated)'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _interestsController,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Interests (comma-separated)'),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: saveState.isLoading ? null : () => _save(user.name),
                  child: saveState.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Save'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
