# Auth feature

Scope (Phase 3): Firebase Auth email/password sign-up and sign-in, role selection
(student / startup founder), session persistence via `authStateChanges()` stream,
and route guarding based on auth + role state.

Planned structure:
- `application/` — `authControllerProvider` (AsyncNotifier), `authStateProvider` (StreamProvider wrapping FirebaseAuth.authStateChanges)
- `presentation/` — sign-in screen, sign-up screen, role-selection screen
- Repository interface lives in `lib/domain/auth/`, Firebase implementation in `lib/data/auth/`
