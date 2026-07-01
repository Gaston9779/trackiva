# Report Specification

## PDF Layout

1. Cover: user, VAT/fiscal code, vehicle, period, generated version.
2. Summary: business/private km, trip count, tolls, fuel/energy, parking, restaurants, customs/vignettes/tunnels, documented and undocumented expenses.
3. Reimbursement: km, rate, source (`manuale`, `ACI`, `policy mandante`), total.
4. Trip detail table: date, from, to, client, mandate, purpose, km, toll, estimated fuel/energy, notes.
5. Expense detail table: date, merchant, VAT, category, amount, payment method, trip link, document state.
6. OCR audit: low confidence fields and corrections.
7. Residual anomalies.

## Excel Sheets

- `Summary`
- `Trips`
- `Expenses`
- `Vehicles`
- `Clients`
- `Mandates`
- `OCR_Audit`
- `Anomalies`

## Versioning

Each generation creates a `report_versions` row with monotonically increasing `version_number`, storage paths, timestamp, and change summary.

