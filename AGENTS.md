# AGENTS.md

## Where to Look First

- Start with `README.md` (overview, build instructions) and `pubspec.yaml` (Flutter/Dart SDK constraints and dependencies).
- App code lives under `lib/src/` in a feature-first layout (`features/home`, `features/app_info`, `features/download`, `features/theme`), with shared providers and helpers in `lib/src/utils/` and `lib/src/constants/`.
- High-level black-box tests live in `test/`, with shared test harness and fakes in `test/helpers/`.

## Key Rules

- **Never edit generated localization files directly:** Update `.arb` files under `lib/translations/` and run `flutter gen-l10n`.
- **Prefer self-explanatory code over comments:** Make file names, method names, variables, and test descriptions clear and unambiguous without being overly verbose. Avoid tautological comments; only comment non-obvious invariants or Linux/widget workarounds.
- **Separate logical groups with blank lines:** Use blank lines like visual paragraphs to mark where one logical step ends and the next begins.
- **Order files top-down (public-first):** Place public widgets, providers, and functions above private helpers, and order helpers in stepdown order after their callers.
- **Keep files focused and under 400 lines:** Split into smaller modules rather than letting a file grow past 400 lines.
- **Avoid unnecessary abstractions:** Don't add pass-through layers; extract helpers only where it genuinely simplifies control flow or eliminates repetition.
- **Inject external dependencies via Riverpod:** Use providers like `dioProvider` and `programUtilsProvider` instead of instantiating `Dio()` or spawning processes directly inside widgets, keeping business logic testable.
- **Keep code conventional and non-redundant:** Follow `flutter_lints` and standard Dart/Flutter/Riverpod idioms; remove unused code, imports, and duplicate helpers.

## Verification Checklist

Run before finishing any code change:

```bash
dart format --output=none --set-exit-if-changed lib test
dart analyze
flutter test
```
