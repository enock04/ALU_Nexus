# Domain layer

Plain Dart models and repository *interfaces*, with no Firebase imports.
This is what keeps the app testable — a widget test can provide a fake
implementation of a repository interface without touching Firestore.
