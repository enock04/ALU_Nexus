import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/startups/startup.dart';
import '../../auth/application/auth_providers.dart';
import '../application/startup_providers.dart';

/// Startup creation form (first-time) or resubmission form (after a
/// rejection) — [existing] distinguishes the two: resubmission edits an
/// already-created doc's details and flips it back to pending.
class CreateStartupScreen extends ConsumerStatefulWidget {
  const CreateStartupScreen({super.key, this.existing});

  final Startup? existing;

  @override
  ConsumerState<CreateStartupScreen> createState() => _CreateStartupScreenState();
}

class _CreateStartupScreenState extends ConsumerState<CreateStartupScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.existing?.name);
  late final _descriptionController = TextEditingController(text: widget.existing?.description);
  late final _categoryController = TextEditingController(text: widget.existing?.category);
  late final _websiteController = TextEditingController(text: widget.existing?.website);

  bool get _isResubmit => widget.existing != null;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final website = _websiteController.text.trim();
    final controller = ref.read(startupControllerProvider.notifier);

    if (_isResubmit) {
      controller.resubmit(
        startupId: widget.existing!.id,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _categoryController.text.trim(),
        website: website.isEmpty ? null : website,
      );
    } else {
      controller.createStartup(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _categoryController.text.trim(),
        website: website.isEmpty ? null : website,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(startupControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isResubmit ? 'Edit & resubmit' : 'Register your startup'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
            onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!_isResubmit) ...[
                  Text(
                    'Only startups verified as part of the ALU ecosystem can post opportunities. '
                    'An admin will review this before you can post.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 20),
                ],
                if (_isResubmit && widget.existing!.reviewNotes != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('Admin feedback: ${widget.existing!.reviewNotes}'),
                  ),
                  const SizedBox(height: 20),
                ],
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Startup name'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a description' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _categoryController,
                  decoration: const InputDecoration(labelText: 'Category (e.g. edtech, fintech)'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a category' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _websiteController,
                  decoration: const InputDecoration(labelText: 'Website (optional)'),
                ),
                if (state.hasError) ...[
                  const SizedBox(height: 12),
                  Text(
                    state.error.toString(),
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: state.isLoading ? null : _submit,
                  child: state.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Text(_isResubmit ? 'Resubmit for review' : 'Submit for verification'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
