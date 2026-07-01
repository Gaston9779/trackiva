# API Contracts

All endpoints require Supabase JWT. Edge Functions validate `user_id == auth.uid()`.

## POST `/ocr/receipt`

Input: multipart image plus optional `trip_id`, `location`, `timestamp`.

Output:

```json
{
  "data": "YYYY-MM-DD|null",
  "ora": "HH:mm|null",
  "importo_totale": 0,
  "partita_iva_emittente": "string|null",
  "merchant_name": "string|null",
  "categoria_spesa": "carburante",
  "payment_method": "cash",
  "confidence": 0.91,
  "field_confidence": {
    "data": 0.9,
    "ora": 0.7,
    "importo_totale": 0.95,
    "partita_iva_emittente": 0.8,
    "merchant_name": 0.86,
    "categoria_spesa": 0.9
  },
  "warnings": [],
  "raw_text": "..."
}
```

Validations: Italian VAT must be 11 digits, amount numeric, category enum, confidence in `[0,1]`. Low confidence or probable duplicate creates an anomaly.

## POST `/routes/enrich-trip`

Input: `trip_id`, origin/destination, sampled points, vehicle toll class.

Output: distance, duration, encoded polyline, toll road presence, toll estimate if provider supports it, route warnings.

## POST `/reports/monthly`

Input: `period_month`, `include_receipts_zip`, optional filters.

Output: `monthly_report_id`, `version_number`, `pdf_url`, `xlsx_url`, optional `zip_url`, `summary`, `residual_anomalies`.

## POST `/sync/push`

Input: ordered mutations from local `sync_queue`.

Output: accepted IDs, conflicts, validation errors. Server uses `client_updated_at` for conflict detection.

## GET `/sync/pull?since=timestamp`

Output: changed rows grouped by table, including soft-deleted records.

