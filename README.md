# AdventEMR Patient Mobile App

Flutter patient portal for **emr-v2** (`/api/portal/*` and `/api/public/*`). Multi-tenant clinic gateway URL + tenant slug, Calm Ledger design system, InstaMed billing, HIPAA app lock, and 5-pillar navigation.

## Configure clinic connection

On the sign-in screen, open **Clinic connection settings**:

- **Gateway URL:** `https://<your-emr-v2-host>/api`
- **Tenant slug:** clinic tenant identifier used by `POST /api/portal/auth/login`

## Local development

```bash
flutter pub get
flutter analyze
flutter test
```

Point the gateway URL at your running emr-v2 gateway (default in code: `http://127.0.0.1:3000/api`).

## Deep links

- Password reset: `adventpatient://reset-password?email=...&token=...&tenant=...`
- Invite registration: `adventpatient://register/<token>`
- Manage booking: `adventpatient://booking/manage/<token>` (HTTPS: `https://<gateway>/app-link/booking/manage/<token>`)

## Android privacy

`FLAG_SECURE` is enabled via `com.adventemr.patient/privacy` in `MainActivity` to reduce PHI exposure in recents screenshots.