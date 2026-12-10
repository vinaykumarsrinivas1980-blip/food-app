# Changelog

All notable changes to this project are documented in this file.

## [Unreleased]

### Security
- Removed hardcoded Gemini API keys from `lib/utils/security_utils.dart` and `lib/services/food_service.dart`.
- Replaced hardcoded Firebase credentials in `lib/firebase_options.dart` with `--dart-define` environment lookups and added graceful guest/offline fallback in `main.dart`, `AuthService`, and dashboard screens.
- Added `.env` and `backend_node/.env` rules to `.gitignore` and documented all required/optional variables in `.env.example` and `backend_node/.env.example`.

### Architecture & Code Quality
- Extracted 12,631 CSV-imported food catalog entries out of `lib/data/food_catalog_seed.dart` (213k+ LOC) into `assets/data/food_catalog_extended.json` with lazy asset loading in `FoodCatalogService.loadExtendedCatalog()`.
- Partitioned curated food catalogs and `theseus_food_seed.dart` into modular <410-line files under `lib/data/catalog/` and `lib/data/theseus/`.
- Added structured JSON logging (`lib/utils/app_logger.dart`) with secret redaction and user-friendly error mapping (`lib/utils/error_formatter.dart`) across services and auth/profile screens.
- Fixed an async initialization race condition in `WorkoutService._ensureStarted()`.
- Added structured JSON logging, `/health`, and `/metrics` endpoints to `backend_node/server.js`.

### Testing, CI & Infrastructure
- Added `Dockerfile.web`, `backend_node/Dockerfile`, `docker/nginx.conf`, and `docker-compose.yml` for one-command containerized startup.
- Added Dart unit tests for `SecurityUtils`, `AppLogger`, `ErrorFormatter`, `IndianMealResult`, `FoodDetectionResult`, `HydrationService`, `WeightService`, `WorkoutService`, `FoodLogService`, `GamificationService`, `GeminiFoodDetector`, `RoboflowNutritionService`, and `CalzAICoachService`.
- Added Node.js backend tests (`backend_node/test/server.test.js`) and wired the backend test job into `.github/workflows/ci.yml`.
