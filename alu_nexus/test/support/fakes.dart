import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:alu_nexus/domain/auth/app_user.dart';
import 'package:alu_nexus/domain/auth/auth_repository.dart';
import 'package:alu_nexus/domain/auth/user_repository.dart';
import 'package:alu_nexus/features/auth/application/auth_providers.dart';

/// Signed-out fake — real [FirebaseAuthRepository]/[FirestoreUserRepository]
/// both eagerly touch `FirebaseAuth.instance`/`FirebaseFirestore.instance` in
/// their constructors, which throws in a plain `flutter_test` environment
/// (no Firebase app has been initialized). These fakes never touch Firebase,
/// so any screen under test that incidentally reads auth state (e.g. for a
/// role-based back button) resolves to "signed out" instead of crashing.
class FakeAuthRepository implements AuthRepository {
  @override
  Stream<String?> authStateChanges() => Stream.value(null);

  @override
  String? get currentUserId => null;

  @override
  Future<String> signUp({required String email, required String password}) =>
      throw UnimplementedError('not exercised by this test');

  @override
  Future<void> signIn({required String email, required String password}) =>
      throw UnimplementedError('not exercised by this test');

  @override
  Future<void> signOut() => throw UnimplementedError('not exercised by this test');
}

class FakeUserRepository implements UserRepository {
  @override
  Future<void> createUser(AppUser user) => throw UnimplementedError('not exercised by this test');

  @override
  Future<AppUser?> getUser(String uid) => throw UnimplementedError('not exercised by this test');

  @override
  Stream<AppUser?> watchUser(String uid) => Stream.value(null);

  @override
  Future<void> linkStartup(String uid, String startupId) => throw UnimplementedError('not exercised by this test');

  @override
  Future<void> setOpportunitySaved({required String uid, required String opportunityId, required bool saved}) =>
      throw UnimplementedError('not exercised by this test');

  @override
  Future<void> updateProfile({
    required String uid,
    required String name,
    String? bio,
    List<String>? skills,
    List<String>? interests,
  }) =>
      throw UnimplementedError('not exercised by this test');
}

/// Base overrides every widget test should include, so any provider chain
/// that bottoms out in auth/user state resolves to "signed out" rather than
/// throwing. Add screen-specific overrides (e.g. `myApplicationsProvider`)
/// on top of this list.
List<Override> testAuthOverrides() => [
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      userRepositoryProvider.overrideWithValue(FakeUserRepository()),
    ];
