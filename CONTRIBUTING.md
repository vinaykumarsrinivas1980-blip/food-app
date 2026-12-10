# Contributing to ARTI Health

Thank you for contributing! Follow these guidelines to keep the codebase clean, testable, and secure.

## Development Workflow

1. **Branch from `main`** using a short descriptive branch name (e.g., `feat/hydration-goal-alerts`, `fix/workout-session-race`).
2. **Keep commits small and focused**: pair every feature or bug fix with automated tests that verify the behavior.
3. **Never commit secrets**:
   - Do not commit `.env`, `backend_node/.env`, API keys, or Firebase credentials.
   - Use `.env.example` / `backend_node/.env.example` and `--dart-define` for configuration.
4. **Follow code modularity & error-handling conventions**:
   - Keep seed/catalog partitions modular (`lib/data/catalog/`, `lib/data/theseus/`, `assets/data/`).
   - Log errors with `AppLogger` (Dart) or `logEvent` (Node) and surface friendly messages via `ErrorFormatter`.

## Required Pre-PR Checks

```bash
flutter analyze --no-fatal-infos
flutter test
cd backend_node && npm test
```

For UI or API changes, also run the Playwright & E2E suites:

```bash
flutter build web
npm run test:all
```
