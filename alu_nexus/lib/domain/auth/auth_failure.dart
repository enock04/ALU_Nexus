/// A user-facing auth error, decoupled from any Firebase exception type so
/// the presentation layer never needs to import `firebase_auth`.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
