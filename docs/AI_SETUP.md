# AI Setup

Use only server-side secrets. Do not put `OPENAI_API_KEY` in Flutter, Netlify
public env vars, screenshots, or committed files.

## Models

- Receipt OCR: `gpt-5.4-mini`
- Monthly report helper, anomaly notes, accountant message: `gpt-5.4-nano`
- Allowed fallback set: `gpt-5.4-mini`, `gpt-5.4-nano`

## Supabase Secrets

Set these in Supabase dashboard or CLI:

```bash
supabase secrets set OPENAI_API_KEY="..."
supabase secrets set OPENAI_OCR_MODEL="gpt-5.4-mini"
supabase secrets set OPENAI_REPORT_MODEL="gpt-5.4-nano"
```

## Deploy Functions

```bash
supabase functions deploy ocr-receipt
supabase functions deploy report-assistant
```

## App Build Defines

Build the app with the deployed function URL:

```bash
flutter build apk --debug \
  --dart-define=OCR_ENDPOINT="https://PROJECT_REF.functions.supabase.co/ocr-receipt"
```

For web:

```bash
flutter build web --release \
  --dart-define=OCR_ENDPOINT="https://PROJECT_REF.functions.supabase.co/ocr-receipt"
```

