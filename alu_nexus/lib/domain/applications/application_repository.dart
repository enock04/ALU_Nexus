import 'application.dart';

/// Reads/writes `applications/{id}`.
///
/// [submit] does a Firestore transaction: it creates the application doc
/// *and* increments the opportunity's denormalized `applicantCount` in one
/// atomic write — see docs/Phase1_Architecture_and_Firestore_Schema.md §4.3
/// ("applicantCount ... updated via transaction/Cloud Function"). This
/// project has no Cloud Functions, so the transaction runs client-side.
abstract class ApplicationRepository {
  /// Deterministic `{opportunityId}_{studentId}` id — the caller builds the
  /// [Application] to pass to [submit] with this as its id.
  String idFor({required String opportunityId, required String studentId});

  Future<void> submit(Application application);

  Future<void> updateStatus({
    required String applicationId,
    required ApplicationStatus status,
    String? note,
  });

  /// The signed-in student's own application for one opportunity, or null if
  /// they haven't applied — backs the "Apply" button's applied/not-applied
  /// state. Uses a deterministic `{opportunityId}_{studentId}` doc id (see
  /// the data-layer implementation) so this is a single doc read, and so a
  /// student can never end up with two applications for the same posting.
  Stream<Application?> watchMyApplication({required String opportunityId, required String studentId});

  /// The signed-in student's applications, newest first — their tracker.
  Stream<List<Application>> watchByStudent(String studentId);

  /// All applicants for one of a founder's postings, newest first.
  ///
  /// [founderUid] is redundant with the security rules (which already check
  /// `founderUid == request.auth.uid` per document) but must still be passed
  /// as an actual query filter: Cloud Firestore validates a `list` query
  /// against rules using only the query's own `where`/`orderBy` clauses, not
  /// the data of the documents it would return, so a rule condition on a
  /// field the query itself doesn't filter on is always rejected up front —
  /// see https://firebase.google.com/docs/firestore/security/rules-query
  /// ("Rules aren't filters"). Adding this filter is what lets Firestore
  /// prove every possible result satisfies the rule.
  Stream<List<Application>> watchByOpportunity({required String opportunityId, required String founderUid});
}
