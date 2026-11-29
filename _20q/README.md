# 20Q

A deterministic, fully offline Twenty Questions game built with Flutter, Riverpod, Drift/SQLite, and `go_router`.

The app ships a curated local knowledge base and uses Bayesian candidate updates plus expected information gain to select each question. Gameplay makes no network or LLM calls.

## Run

```sh
flutter pub get
dart run build_runner build
flutter run
```

## Verify

```sh
flutter analyze
flutter test
dart run tool/validate_knowledge.dart
dart run tool/simulate.dart
dart run tool/simulate.dart --noisy
dart run tool/benchmark.dart
```

The inference code lives in `lib/engine` and has no Flutter dependency. Drift persists knowledge, game history, answers, statistics, and user-entered unknown concepts. Debug builds include an expandable diagnostics panel with entropy, candidate rankings, and question information gain.
