# ALU Nexus — project status and handoff

Written for continuity when switching tools (from Cowork to Claude Code in
VS Code). Read this first, alongside `Phase1_Architecture_and_Firestore_Schema.md`.

## What this project is

A Flutter + Firebase mobile app connecting ALU students with verified,
ALU-ecosystem student-led startups for internships/project work. Built for
a course final project — see the rubric mapping below, it drives a lot of
the "why" behind decisions made so far.

## Key decisions already made (don't re-litigate without reason)

- State management: **Riverpod** (flutter_riverpod + riverpod_annotation).
- Startup gatekeeping: **admin-approval verification workflow** — a startup
  submits proof, an admin approves/rejects, only approved startups can post.
- Extra features beyond the minimum: **application tracking + notifications**,
  and **real-time messaging** between student and startup.
- Target platform: **Android emulator/device** (must not be web-only —
  the assignment explicitly disqualifies web-only submissions).
- Firebase project already exists; not yet linked to the Flutter app
  (`flutterfire configure` has not been run yet as of this handoff).
- GitHub repo already exists and is cloned locally at this folder
  (`ALU_Nexus/`), with `alu_nexus/` as the Flutter project inside it.

## Phase status

| Phase | Status |
|---|---|
| 1. Architecture & Firestore schema | Done — `docs/Phase1_Architecture_and_Firestore_Schema.md` + 2 diagrams |
| UI reference mockups | Done (reference only) — `docs/ALU_Nexus_UI_Mockups.html` |
| 2. Flutter + Firebase scaffolding | Scaffolded but **not yet verified locally** — see "Immediate next steps" |
| 3. Auth & onboarding | Not started |
| 4. Startup profiles & admin verification | Not started |
| 5. Opportunity posting (CRUD) | Not started |
| 6. Opportunity discovery & search | Not started |
| 7. Applications, tracking & notifications | Not started |
| 8. Messaging | Not started |
| 9. UI/UX polish pass | Not started |
| 10. Testing | Not started |
| 11. Technical report | Not started |
| 12. Demo video prep | Not started |

## Immediate next steps (Phase 2 cleanup, do these first)

The Cowork sandbox that built the scaffold had no Flutter SDK and a
network allowlist that blocked pub.dev/dl.google.com, so none of this has
been compiled or dependency-resolved yet:

1. `cd alu_nexus && flutter pub get` — if resolution fails on a version
   pin, run `flutter pub upgrade --major-versions` (see the note at the
   bottom of `pubspec.yaml`).
2. `flutter analyze` — fix anything it flags before building further.
3. `dart pub global activate flutterfire_cli && flutterfire configure`
   against the existing Firebase project — generates `lib/firebase_options.dart`
   and platform config files, neither of which is committed.
4. Wire `Firebase.initializeApp()` into `lib/main.dart` (there's a TODO
   comment marking exactly where) — this was intentionally left out until
   Firebase is actually linked.
5. `flutter run` on an Android emulator/device and confirm the placeholder
   splash screen renders.
6. Commit. The Cowork sandbox couldn't commit — its mounted copy of your
   repo had a stale/locked `.git/index.lock` it didn't have permission to
   remove. If you hit the same lock locally, close whatever has the repo
   open and delete that file before running git commands.

## Rubric-driven constraints worth keeping visible while building

- Every CRUD/auth feature needs a moment where the Firebase Console can be
  shown live reflecting the app's write — plan for this per feature, not
  as an afterthought before the demo.
- At least one screen must visibly demonstrate state propagating live
  across the app (application status tracker is the intended one).
- Assignment gives a **zero for >50% AI-generated code**, and penalizes
  code the student can't explain live. Whatever tool is doing the typing,
  make sure you can walk through the logic unaided before moving to the
  next phase.
- Must run on an Android emulator or physical device — never grade/demo
  from a browser build.
- Final deliverables: GitHub repo link, 7–10 min demo video, PDF technical
  report named `StudentName_FinalFlutterProject.pdf` (APA or IEEE
  citations), with architecture diagrams, schema, screenshots, and
  challenges/lessons-learned sections.

## Folder map

```
alu_nexus/lib/core/          theme, router, shared widgets, constants
alu_nexus/lib/features/<x>/  one folder per feature, each has a README
                              describing scope + which phase fills it in
alu_nexus/lib/domain/        models + repository interfaces (no Firebase)
alu_nexus/lib/data/          Firebase-backed repository implementations
docs/                        this file, architecture doc, diagrams, mockups
```
