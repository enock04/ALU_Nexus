import 'app_user.dart';

/// Reads/writes `users/{uid}` documents.
abstract class UserRepository {
  Future<void> createUser(AppUser user);

  Future<AppUser?> getUser(String uid);

  Stream<AppUser?> watchUser(String uid);

  /// Sets `startupId` once a startup founder creates their startup.
  Future<void> linkStartup(String uid, String startupId);

  /// Adds/removes an id from the student's `savedOpportunityIds` bookmarks.
  Future<void> setOpportunitySaved({required String uid, required String opportunityId, required bool saved});

  /// Updates the editable subset of a profile — never `role` or `email`,
  /// which the security rules pin (role) or which is sourced from Firebase
  /// Auth (email), not user-editable here.
  Future<void> updateProfile({
    required String uid,
    required String name,
    String? bio,
    List<String>? skills,
    List<String>? interests,
  });
}
