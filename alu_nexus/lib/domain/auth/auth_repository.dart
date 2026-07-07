/// Wraps Firebase Auth session state. Emits/returns only the signed-in
/// user's uid — richer profile data (role, name, ...) lives in the
/// `users/{uid}` Firestore document via [UserRepository], not here.
abstract class AuthRepository {
  Stream<String?> authStateChanges();

  String? get currentUserId;

  /// Creates the Firebase Auth account and returns the new user's uid.
  Future<String> signUp({required String email, required String password});

  Future<void> signIn({required String email, required String password});

  Future<void> signOut();
}
