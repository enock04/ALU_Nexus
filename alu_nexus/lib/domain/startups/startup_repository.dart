import 'startup.dart';

/// Reads/writes `startups/{id}`.
///
/// Verification document upload (Cloud Storage) is deferred: it requires
/// the Blaze billing plan, which this project isn't on yet. `Startup.
/// verificationDocUrls` stays in the schema and is always empty for now —
/// re-add an uploadVerificationDoc-style method here when that lands.
abstract class StartupRepository {
  /// A fresh, unused startup id, generated client-side before the doc exists.
  String newId();

  Future<void> createStartup(Startup startup);

  /// One-shot fetch, e.g. to read `founderUid` when a student applies (see
  /// ApplicationController.apply's doc comment on why that's denormalized).
  Future<Startup?> getStartup(String id);

  Stream<Startup?> watchStartup(String id);

  /// All startups currently awaiting admin review.
  Stream<List<Startup>> watchPendingVerifications();

  /// Founder edits their own startup's details and/or resubmits
  /// (rejected -> pending) after addressing admin feedback.
  Future<void> updateDetails({
    required String startupId,
    required String name,
    required String description,
    required String category,
    String? website,
    bool resubmit = false,
  });

  Future<void> review({
    required String startupId,
    required String adminUid,
    required VerificationStatus status,
    String? notes,
  });
}
