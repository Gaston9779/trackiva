# Local Drift Schema

The local database mirrors Supabase for offline-first behavior. Every table has:

- `id`
- `user_id` where user-owned
- `created_at`
- `updated_at`
- `client_updated_at`
- `deleted_at`
- `sync_status`

Tables to implement in Drift:

- `user_profiles`: profile type, identity fields, accountant email.
- `vehicles`: plate, make/model/year, fuel type, consumption, manual/ACI cost, toll class, Bluetooth device.
- `trips`: vehicle/client/mandate links, timestamps, route labels, coordinates, distances, costs, classification, purpose, notes.
- `trip_points`: timestamp, lat/lng, accuracy, speed, heading, battery.
- `trip_segments`: route sections, toll/highway/border/ferry metadata.
- `trip_stops`: pause windows, place type, suggestion.
- `expenses`: category, amount, receipt/trip links, merchant, payment method, reimbursement flags, confidence.
- `receipts`: local file path, remote storage path, OCR JSON, raw text, confidence.
- `clients`: name, address, VAT, contact, mandate, notes.
- `mandates`: name, VAT, contact email, reimbursement policy JSON.
- `monthly_reports`: period, status, summary JSON.
- `report_versions`: version, generated paths, change summary.
- `anomalies`: entity, code, message, severity, status, metadata.
- `sync_queue`: entity mutation payload, operation, attempts, last error.
- `toll_estimates`: provider, amount, confidence, status, route metadata.
- `fuel_cost_profiles`: source, cost per km, fuel/energy unit price, validity range.
- `privacy_zones`: name, type, center, radius.
- `tracking_events`: native/app tracking events with payload.
- `audit_logs`: actor, action, entity, before/after JSON.

The checked-in `lib/src/infrastructure/local/app_database.dart` starts with the most important MVP tables and should be expanded table-by-table before running code generation.

