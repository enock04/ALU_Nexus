import 'opportunity.dart';

/// Reads/writes `opportunities/{id}`. Creation/updates are restricted by
/// Firestore rules to the approved founder of the posting's own startup —
/// see firestore.rules for the enforcement, not just this interface.
abstract class OpportunityRepository {
  String newId();

  Future<void> createOpportunity(Opportunity opportunity);

  Future<void> updateOpportunity(Opportunity opportunity);

  Future<void> setStatus({required String opportunityId, required OpportunityStatus status});

  Future<void> deleteOpportunity(String opportunityId);

  Stream<Opportunity?> watchOpportunity(String id);

  /// All postings for one startup, newest first.
  Stream<List<Opportunity>> watchByStartup(String startupId);

  /// Open postings for student discovery, newest first, live. [limit] grows
  /// as the student scrolls ("load more"), so this stays a single reactive
  /// query rather than mixing streaming with cursor-based pagination.
  Stream<List<Opportunity>> watchOpen({OpportunityCategory? category, required int limit});
}
