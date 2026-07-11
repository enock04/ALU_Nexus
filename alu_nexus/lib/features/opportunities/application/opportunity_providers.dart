import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/opportunities/firestore_opportunity_repository.dart';
import '../../../domain/opportunities/opportunity.dart';
import '../../../domain/opportunities/opportunity_repository.dart';
import '../../auth/application/auth_providers.dart';
import '../../startups/application/startup_providers.dart';

final opportunityRepositoryProvider = Provider<OpportunityRepository>((ref) => FirestoreOpportunityRepository());

/// The signed-in founder's own postings, newest first. Empty until their
/// startup is approved. Transitively depends on auth state via
/// [currentFounderStartupProvider], so it's safe across account switches —
/// see the comment on [pendingVerificationsProvider] for why that matters.
final myOpportunitiesProvider = StreamProvider<List<Opportunity>>((ref) {
  final startup = ref.watch(currentFounderStartupProvider).valueOrNull;
  if (startup == null) return Stream.value(const []);
  return ref.watch(opportunityRepositoryProvider).watchByStartup(startup.id);
});

/// A single opportunity by id, for the edit form. See
/// [pendingVerificationsProvider] for why this watches auth state directly.
final opportunityByIdProvider = StreamProvider.family<Opportunity?, String>((ref, id) {
  ref.watch(authStateChangesProvider);
  return ref.watch(opportunityRepositoryProvider).watchOpportunity(id);
});

final opportunityControllerProvider = AsyncNotifierProvider<OpportunityController, void>(OpportunityController.new);

class OpportunityController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> create({
    required String title,
    required String description,
    required OpportunityCategory category,
    required OpportunityType type,
    required OpportunityLocation location,
    required List<String> skillsRequired,
    required String durationLabel,
    required OpportunityStatus status,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final startup = ref.read(currentFounderStartupProvider).valueOrNull;
      if (startup == null) throw StateError('No approved startup.');

      final repo = ref.read(opportunityRepositoryProvider);
      final now = DateTime.now();

      await repo.createOpportunity(Opportunity(
        id: repo.newId(),
        startupId: startup.id,
        startupName: startup.name,
        title: title,
        description: description,
        category: category,
        type: type,
        location: location,
        skillsRequired: skillsRequired,
        durationLabel: durationLabel,
        status: status,
        applicantCount: 0,
        createdAt: now,
        updatedAt: now,
      ));
    });
  }

  Future<void> edit(Opportunity opportunity) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(opportunityRepositoryProvider).updateOpportunity(opportunity));
  }

  Future<void> setStatus({required String opportunityId, required OpportunityStatus status}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(opportunityRepositoryProvider).setStatus(opportunityId: opportunityId, status: status),
    );
  }

  Future<void> delete(String opportunityId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(opportunityRepositoryProvider).deleteOpportunity(opportunityId));
  }
}
