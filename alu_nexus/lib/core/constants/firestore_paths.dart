/// Firestore collection names, kept as constants so nothing is a magic
/// string when repositories are written in later phases. Mirrors
/// docs/Phase1_Architecture_and_Firestore_Schema.md — keep both in sync.
class FirestorePaths {
  FirestorePaths._();

  static const String users = 'users';
  static const String startups = 'startups';
  static const String opportunities = 'opportunities';
  static const String applications = 'applications';
  static const String conversations = 'conversations';
  static const String messagesSubcollection = 'messages';
  static const String notifications = 'notifications';
}
