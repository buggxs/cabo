# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
# Install dependencies (Android builds require Java 17, same as CI)
fvm flutter pub get

# Run the app
fvm flutter run

# Run all tests
fvm flutter test

# Run a single test file
fvm flutter test test/path/to/test_file.dart

# Lint (all three run in CI; rules are configured in analysis_options.yaml)
fvm flutter analyze
fvm dart run custom_lint                           # project rules from tools/cabo_lints
fvm dart pub global run bloc_tools:bloc lint .     # needs: fvm dart pub global activate bloc_tools

# Format check (used in CI)
dart format . --set-exit-if-changed

# Regenerate JSON serialization / mocks after model changes
fvm flutter pub run build_runner build --delete-conflicting-outputs
```

Flutter version is managed via FVM; the pinned version is in `.fvmrc`.

## Code style

**Comments:** Write comments in English only, and only where they are truly necessary to explain very complex sections. Prefer self-explanatory code (clear naming, small methods) over comments.

## Lint rules

Code style and architecture conventions are enforced by lint rules instead of being listed here: built-in rules in `analysis_options.yaml`, project specific rules in `tools/cabo_lints` (run via `custom_lint`) and `bloc_lint`. All three linters must report no findings before work is considered done.

**Propose new rules:** When you run into a bug, a regression or a recurring review finding during development that a lint rule could have prevented, propose adding such a rule (a built-in one, or a new custom rule in `tools/cabo_lints`) and say how many findings it would produce in the existing code. Implement it only after it was confirmed.

## Architecture

Flutter app for the Cabo card game — a digital scoreboard with local persistence and optional Firebase cloud sync.

**Layer structure:**

- `lib/domain/` — business models and repository interfaces, organized by feature (`game`, `player`, `round`, `rule_set`, `rating`, `application`). Models use `json_serializable` (generated `.g.dart` files) and `equatable`.
- `lib/components/` — feature modules, each containing `screens/`, `cubit/`, and `widgets/`. State is managed with Cubit (flutter_bloc).
- `lib/core/` — cross-cutting infrastructure: `app_service_locator.dart` (GetIt DI setup), `app_navigator/` (route definitions + navigation service), `local_storage_service/` (SharedPreferences wrapper).
- `lib/common/` — shared widgets and the design system (`cabo_theme.dart`).
- `lib/l10n/` — ARB-based localizations for German and English.
- `lib/misc/utils/` — small helpers (logger mixin, dialogs, date parsing).

**Firebase backend:** Cloud Functions, `firestore.rules`, `storage.rules` and the feedback
dashboard live in a separate repository at `~/workspace/web/cabo` and are deployed from there.
This repository only carries the FlutterFire config -- it deliberately holds no rules files and
no `firestore`/`storage` keys in `firebase.json`, so rules can never be deployed from here.

**Dependency injection:** All services and repositories are registered in `lib/core/app_service_locator.dart` using GetIt. Access them via `getIt<SomeService>()`.

**State management:** Each feature's Cubit lives in `components/<feature>/cubit/`. State classes use Equatable. Use `bloc_test` and `mockito` for tests.

**Persistence:**
- Local: SharedPreferences via `LocalStorageRepository`, with feature-specific repositories (`LocalGameRepository`, `LocalPlayerRepository`, etc.).
- Cloud: Firestore via `public_game_service.dart`; every user is signed in anonymously on start, and can upgrade to a real account via Google Sign-In or e-mail and password (`AuthService`, tracked by `ApplicationCubit`). Publishing a game requires a confirmed e-mail address, enforced in `firestore.rules`.

**Navigation:** Use `NavigationService` (registered in GetIt) rather than calling `Navigator` directly.

**Code generation:** After editing any model annotated with `@JsonSerializable` or after adding Mockito `@GenerateMocks`, run `build_runner` to regenerate `.g.dart` files.
