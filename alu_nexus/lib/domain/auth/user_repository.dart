import 'app_user.dart';

/// Reads/writes `users/{uid}` documents.
abstract class UserRepository {
  Future<void> createUser(AppUser user);

  Future<AppUser?> getUser(String uid);

  Stream<AppUser?> watchUser(String uid);
}
