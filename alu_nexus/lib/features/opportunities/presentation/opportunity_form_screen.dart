import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../domain/opportunities/opportunity.dart';
import '../application/opportunity_providers.dart';

/// Create screen when [opportunityId] is null, edit screen otherwise.
class OpportunityFormScreen extends ConsumerWidget {
  const OpportunityFormScreen({super.key, this.opportunityId});

  final String? opportunityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (opportunityId == null) return const _OpportunityFormBody(initial: null);

    final existing = ref.watch(opportunityByIdProvider(opportunityId!));
    return existing.when(
      loading: () => const Scaffold(body: LoadingView()),
      error: (error, _) => Scaffold(body: ErrorView(message: error.toString())),
      data: (opportunity) {
        if (opportunity == null) return const Scaffold(body: ErrorView(message: 'This posting no longer exists.'));
        return _OpportunityFormBody(initial: opportunity);
      },
    );
  }
}

class _OpportunityFormBody extends ConsumerStatefulWidget {
  const _OpportunityFormBody({required this.initial});

  final Opportunity? initial;

  @override
  ConsumerState<_OpportunityFormBody> createState() => _OpportunityFormBodyState();
}

class _OpportunityFormBodyState extends ConsumerState<_OpportunityFormBody> {
  final _formKey = GlobalKey<FormState>();
  late final _titleController = TextEditingController(text: widget.initial?.title);
  late final _descriptionController = TextEditingController(text: widget.initial?.description);
  late final _durationController = TextEditingController(text: widget.initial?.durationLabel);
  late final _skillsController = TextEditingController(text: widget.initial?.skillsRequired.join(', '));
  late OpportunityCategory _category = widget.initial?.category ?? OpportunityCategory.engineering;
  late OpportunityType _type = widget.initial?.type ?? OpportunityType.internship;
  late OpportunityLocation _location = widget.initial?.location ?? OpportunityLocation.remote;

  bool get _isEditing => widget.initial != null;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    _skillsController.dispose();
    super.dispose();
  }

  List<String> get _skills =>
      _skillsController.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

  Future<void> _saveNew(OpportunityStatus status) async {
    if (!_formKey.currentState!.validate()) return;
    final controller = ref.read(opportunityControllerProvider.notifier);
    await controller.create(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _category,
      type: _type,
      location: _location,
      skillsRequired: _skills,
      durationLabel: _durationController.text.trim(),
      status: status,
    );
    if (mounted && !ref.read(opportunityControllerProvider).hasError) context.pop();
  }

  Future<void> _saveEdits() async {
    if (!_formKey.currentState!.validate()) return;
    final current = widget.initial!;
    final controller = ref.read(opportunityControllerProvider.notifier);
    await controller.edit(Opportunity(
      id: current.id,
      startupId: current.startupId,
      startupName: current.startupName,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _category,
      type: _type,
      location: _location,
      skillsRequired: _skills,
      durationLabel: _durationController.text.trim(),
      status: current.status,
      applicantCount: current.applicantCount,
      createdAt: current.createdAt,
      updatedAt: current.updatedAt,
    ));
    if (mounted && !ref.read(opportunityControllerProvider).hasError) context.pop();
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete posting?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true) return;

    // Navigate away before the delete completes, not after: once the doc is
    // gone, this screen's own live listener (opportunityByIdProvider) flips
    // to "not found" and swaps out this whole widget — disposing this
    // State before a post-await `context.pop()` could ever run, stranding
    // the user on a dead-end screen with no way back.
    if (!mounted) return;
    final id = widget.initial!.id;
    context.pop();
    await ref.read(opportunityControllerProvider.notifier).delete(id);
  }

  Future<void> _setStatus(OpportunityStatus status) async {
    await ref
        .read(opportunityControllerProvider.notifier)
        .setStatus(opportunityId: widget.initial!.id, status: status);
    if (mounted && !ref.read(opportunityControllerProvider).hasError) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(opportunityControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit posting' : 'New posting'),
        actions: [
          if (_isEditing)
            IconButton(icon: const Icon(Icons.delete_outline), tooltip: 'Delete', onPressed: _delete),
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
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 4,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a description' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<OpportunityCategory>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    for (final c in OpportunityCategory.values) DropdownMenuItem(value: c, child: Text(c.value)),
                  ],
                  onChanged: (value) => setState(() => _category = value!),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<OpportunityType>(
                  initialValue: _type,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: [
                    for (final t in OpportunityType.values) DropdownMenuItem(value: t, child: Text(t.value)),
                  ],
                  onChanged: (value) => setState(() => _type = value!),
                ),
                const SizedBox(height: 12),
                SegmentedButton<OpportunityLocation>(
                  segments: const [
                    ButtonSegment(value: OpportunityLocation.remote, label: Text('Remote')),
                    ButtonSegment(value: OpportunityLocation.onCampus, label: Text('On-campus')),
                  ],
                  selected: {_location},
                  onSelectionChanged: (s) => setState(() => _location = s.first),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _durationController,
                  decoration: const InputDecoration(labelText: 'Duration (e.g. "3 months")'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a duration' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _skillsController,
                  decoration: const InputDecoration(labelText: 'Skills required (comma-separated)'),
                ),
                if (state.hasError) ...[
                  const SizedBox(height: 12),
                  Text(
                    state.error.toString(),
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 24),
                if (_isEditing) ...[
                  ElevatedButton(
                    onPressed: state.isLoading ? null : _saveEdits,
                    child: const Text('Save changes'),
                  ),
                  const SizedBox(height: 12),
                  if (widget.initial!.status == OpportunityStatus.draft)
                    OutlinedButton(
                      onPressed: state.isLoading ? null : () => _setStatus(OpportunityStatus.open),
                      child: const Text('Publish'),
                    ),
                  if (widget.initial!.status == OpportunityStatus.open)
                    OutlinedButton(
                      onPressed: state.isLoading ? null : () => _setStatus(OpportunityStatus.closed),
                      child: const Text('Close posting'),
                    ),
                ] else ...[
                  ElevatedButton(
                    onPressed: state.isLoading ? null : () => _saveNew(OpportunityStatus.open),
                    child: state.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Publish'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: state.isLoading ? null : () => _saveNew(OpportunityStatus.draft),
                    child: const Text('Save as draft'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
