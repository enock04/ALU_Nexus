import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/startups/firestore_startup_repository.dart';
import '../../../domain/startups/startup.dart';
import '../../../domain/startups/startup_repository.dart';
import '../../auth/application/auth_providers.dart';

final startupRepositoryProvider = Provider<StartupRepository>((ref) => FirestoreStartupRepository());

/// The signed-in startup founder's own startup, or null if they haven't
/// created one yet. Null for non-founders.
final currentFounderStartupProvider = StreamProvider<Startup?>((ref) {
  final startupId = ref.watch(currentUserProfileProvider).valueOrNull?.startupId;
  if (startupId == null) return Stream.value(null);
  return ref.watch(startupRepositoryProvider).watchStartup(startupId);
});

/// Startups awaiting admin review, oldest first.
///
/// Watches [authStateChangesProvider] purely to force Riverpod to tear down
/// and recreate this stream whenever the signed-in user changes. Without
/// this, a listener that briefly attaches during a sign-out/sign-in
/// transition can receive a permission-denied from Firestore — which the
/// SDK treats as terminal and never retries, even once the new user is
/// fully authenticated — leaving the screen stuck on that error forever.
final pendingVerificationsProvider = StreamProvider<List<Startup>>((ref) {
  ref.watch(authStateChangesProvider);
  return ref.watch(startupRepositoryProvider).watchPendingVerifications();
});

/// A single startup by id, for the admin verification detail screen.
/// See [pendingVerificationsProvider] for why this watches auth state.
final startupByIdProvider = StreamProvider.family<Startup?, String>((ref, id) {
  ref.watch(authStateChangesProvider);
  return ref.watch(startupRepositoryProvider).watchStartup(id);
});

final startupControllerProvider = AsyncNotifierProvider<StartupController, void>(StartupController.new);

class StartupController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> createStartup({
    required String name,
    required String description,
    required String category,
    String? website,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final uid = ref.read(authRepositoryProvider).currentUserId;
      if (uid == null) throw StateError('No signed-in user.');

      final startupRepo = ref.read(startupRepositoryProvider);
      final id = startupRepo.newId();

      await startupRepo.createStartup(Startup(
        id: id,
        name: name,
        description: description,
        founderUid: uid,
        category: category,
        website: website,
        verificationStatus: VerificationStatus.pending,
        verificationDocUrls: const [],
        submittedAt: DateTime.now(),
      ));
      await ref.read(userRepositoryProvider).linkStartup(uid, id);
    });
  }

  Future<void> resubmit({
    required String startupId,
    required String name,
    required String description,
    required String category,
    String? website,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() {
      return ref.read(startupRepositoryProvider).updateDetails(
            startupId: startupId,
            name: name,
            description: description,
            category: category,
            website: website,
            resubmit: true,
          );
    });
  }

  Future<void> review({
    required String startupId,
    required VerificationStatus status,
    String? notes,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final adminUid = ref.read(authRepositoryProvider).currentUserId;
      if (adminUid == null) throw StateError('No signed-in user.');

      return ref.read(startupRepositoryProvider).review(
            startupId: startupId,
            adminUid: adminUid,
            status: status,
            notes: notes,
          );
    });
  }
}
