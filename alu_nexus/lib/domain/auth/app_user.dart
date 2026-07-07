enum UserRole {
  student,
  startupFounder,
  admin;

  String get value => switch (this) {
        UserRole.student => 'student',
        UserRole.startupFounder => 'startup_founder',
        UserRole.admin => 'admin',
      };

  static UserRole fromValue(String value) => switch (value) {
        'student' => UserRole.student,
        'startup_founder' => UserRole.startupFounder,
        'admin' => UserRole.admin,
        _ => throw ArgumentError('Unknown user role: $value'),
      };
}

/// Mirrors `users/{uid}` in docs/Phase1_Architecture_and_Firestore_Schema.md.
class AppUser {
  const AppUser({
    required this.uid,
    required this.role,
    required this.name,
    required this.email,
    required this.createdAt,
    this.photoUrl,
    this.skills = const [],
    this.interests = const [],
    this.bio,
    this.savedOpportunityIds = const [],
    this.startupId,
  });

  final String uid;
  final UserRole role;
  final String name;
  final String email;
  final DateTime createdAt;
  final String? photoUrl;
  final List<String> skills;
  final List<String> interests;
  final String? bio;
  final List<String> savedOpportunityIds;
  final String? startupId;
}
