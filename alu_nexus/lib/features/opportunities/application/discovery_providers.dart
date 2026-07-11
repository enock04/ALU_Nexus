import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/opportunities/opportunity.dart';
import '../../auth/application/auth_providers.dart';
import 'opportunity_providers.dart';

/// Open postings for student discovery. [limit] grows as the student
/// scrolls (a simple "load more" rather than cursor pagination — see
/// [OpportunityRepository.watchOpen]). Watches auth state directly for the
/// same reason [pendingVerificationsProvider] does: a family provider has
/// no other path back to "recreate me when the signed-in user changes."
final openOpportunitiesProvider =
    StreamProvider.family<List<Opportunity>, ({OpportunityCategory? category, int limit})>((ref, args) {
  ref.watch(authStateChangesProvider);
  return ref.watch(opportunityRepositoryProvider).watchOpen(category: args.category, limit: args.limit);
});

/// The signed-in student's bookmarked opportunity ids, for quick lookup.
final savedOpportunityIdsProvider = Provider<Set<String>>((ref) {
  return ref.watch(currentUserProfileProvider).valueOrNull?.savedOpportunityIds.toSet() ?? const {};
});

/// Set by Home's category row just before jumping to the Opportunities tab,
/// so that tab can preset its filter to the tapped category. The
/// Opportunities screen reads and clears this once on entry — it's a
/// one-shot handoff, not a persistent filter.
final pendingOpportunityCategoryProvider = StateProvider<OpportunityCategory?>((ref) => null);

final savedOpportunitiesControllerProvider =
    AsyncNotifierProvider<SavedOpportunitiesController, void>(SavedOpportunitiesController.new);

class SavedOpportunitiesController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> toggleSaved({required String opportunityId, required bool saved}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final uid = ref.read(authRepositoryProvider).currentUserId;
      if (uid == null) throw StateError('No signed-in user.');
      await ref.read(userRepositoryProvider).setOpportunitySaved(uid: uid, opportunityId: opportunityId, saved: saved);
    });
  }
}
