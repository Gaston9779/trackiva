# TrackIVA

Mobile local-first app for Italian professionals who drive for work. TrackIVA records trips, estimates mileage/tolls/fuel or energy costs, captures receipts, links everything to clients/mandates, and prepares monthly PDF/XLSX reports.

## Current Workspace Status

This repository contains an MVP-ready architecture scaffold and product/technical specifications:

- Flutter/Dart clean architecture skeleton with Riverpod.
- Domain entities and services for trips, costs, receipt correlation, anomalies, and sync state.
- Native tracking bridge contract for Android Kotlin and iOS Swift.
- Supabase PostgreSQL schema with RLS.
- Drift local schema.
- API contracts, UX flows, report layouts, test plan, deployment/security plan, and backlog.

Flutter is not installed in the current shell, so this project was scaffolded manually rather than through `flutter create`.

## Structure

```text
lib/src/presentation       Flutter UI, theme, app shell
lib/src/application        Use cases and orchestrators
lib/src/domain             Entities, service algorithms, repository contracts
lib/src/infrastructure     Local DB, remote API, native bridge, sync/OCR/report adapters
supabase/migrations        Supabase SQL schema and RLS
docs                       Architecture, UX, backend contracts, test/deploy/backlog docs
android/.../tracking       Kotlin native tracking module stub
ios/Runner/Tracking        Swift native tracking module stub
```

## Next Build Steps

1. Install Flutter and run `flutter pub get`.
2. Generate platform projects with `flutter create . --platforms=ios,android`.
3. Wire the native tracking files into generated Android/iOS projects.
4. Run Supabase migration `supabase/migrations/001_initial_schema.sql`.
5. Implement Drift code generation with `dart run build_runner build`.

