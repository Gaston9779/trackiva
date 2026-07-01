# Deploy, Security, and Backlog

## Deployment

- Supabase project per environment.
- Apply migrations through Supabase CLI.
- Edge Functions: OCR, route enrichment, monthly report generation, sync validation.
- Storage buckets: `receipts`, `reports`, both private.
- Mobile CI: analyze, test, build Android/iOS, signed release after manual QA.

## Security

- RLS on every user-owned table.
- Storage policies scoped by `auth.uid()` path prefix.
- Edge Functions never trust client `user_id`.
- OCR prompt produces strict schema only; application validates again.
- Audit logs for AI extraction, manual corrections, report generation, sends, deletes.
- Privacy zones applied before report rendering.

## MVP

- Auth, onboarding, vehicle setup.
- Manual trip and automatic tracking bridge.
- Local Drift persistence and sync queue.
- Trip cost estimation.
- Receipt scan/upload/OCR.
- Expense-trip suggestion.
- Anomaly inbox.
- Monthly PDF/XLSX generation.
- Accountant email/link.

## V1

- Better toll provider integration.
- Bluetooth vehicle switching.
- Privacy zones UI.
- Report ZIP with receipt attachments.
- Offline restore and conflict UI.
- Commercialista send history.

## V2

- Accountant web portal.
- Team/company accounts.
- Telepass/UnipolMove import.
- ACI parameter import.
- Advanced recurring merchant/location intelligence.

