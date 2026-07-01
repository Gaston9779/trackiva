# Architecture

## Product Promise

TrackIVA is a local-first mobile assistant: the user drives, works, photographs receipts, and reviews only anomalies before generating a monthly accountant-ready report.

## Stack

- Mobile: Flutter, Dart, Riverpod, clean architecture.
- Native tracking: Android Kotlin and iOS Swift through MethodChannel/EventChannel.
- Local data: SQLite with Drift, client-generated UUIDs, soft delete, sync metadata.
- Backend: Supabase PostgreSQL, Auth, Storage, Edge Functions, RLS.
- OCR: vision model through backend only, strict JSON Schema, no free-form responses.
- Routing: provider abstraction for Google Routes API first, toll provider replaceable.
- Reports: backend generation of PDF/XLSX/ZIP, versioned artifacts in Storage.

## Layers

- `presentation`: screens, design system, navigation, user interactions.
- `application`: use cases, tracking orchestration, sync queue, OCR and report workflows.
- `domain`: entities, repository interfaces, pure algorithms.
- `infrastructure`: Drift, Supabase, native channels, storage, routing, OCR/report adapters.

## Critical Data Flow

1. Native layer emits low-cost motion/Bluetooth/location signals.
2. Flutter state machine decides whether to escalate GPS accuracy.
3. Trip points are written locally first.
4. Route enrichment runs when network is available.
5. Toll/fuel/energy costs create editable estimates and anomalies when incomplete.
6. Receipt image is saved locally, uploaded later, then processed by backend OCR.
7. Expense-trip correlation suggests association with confidence.
8. Monthly report validates unresolved anomalies, generates versioned PDF/XLSX/ZIP.

## Reliability Rules

- Local write precedes every remote write.
- Automation never overwrites manual edits without creating a conflict anomaly.
- Tracking false positives under 500 m or 2 minutes are discarded or marked review.
- Missing toll amount is an anomaly, not a fabricated value.
- Privacy zones mask sensitive addresses in exports.

