import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/auth/firebase_auth_repository.dart';
import '../../../data/auth/firestore_user_repository.dart';
import '../../../domain/auth/app_user.dart';
import '../../../domain/auth/auth_repository.dart';
import '../../../domain/auth/user_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) => FirebaseAuthRepository());

final userRepositoryProvider = Provider<UserRepository>((ref) => FirestoreUserRepository());

/// Emits the signed-in user's uid, or null when signed out.
final authStateChangesProvider = StreamProvider<String?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});

/// The signed-in user's `users/{uid}` profile document, live.
final currentUserProfileProvider = StreamProvider<AppUser?>((ref) {
  final uid = ref.watch(authStateChangesProvider).valueOrNull;
  if (uid == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watchUser(uid);
});

final authControllerProvider = AsyncNotifierProvider<AuthController, void>(AuthController.new);

class AuthController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> signIn({required String email, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).signIn(email: email, password: password),
    );
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final authRepository = ref.read(authRepositoryProvider);
      final userRepository = ref.read(userRepositoryProvider);

      final uid = await authRepository.signUp(email: email, password: password);
      await userRepository.createUser(AppUser(
        uid: uid,
        role: role,
        name: name,
        email: email,
        createdAt: DateTime.now(),
      ));
    });
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(authRepositoryProvider).signOut());
  }
}
