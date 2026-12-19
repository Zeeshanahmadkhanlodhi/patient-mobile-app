# AdventEMR Patient Mobile — emr-v2 Parity Matrix

| Area | Screen / Flow | emr-v2 endpoint(s) | Tests | Gaps |
|---|---|---|---|---|
| Shell | 5-tab navigation + clinic header | — | `widget_shell_test.dart` | — |
| Shell | Proxy context bar + switcher | `GET /portal/proxy-access`, `X-Proxy-Patient-Id` | `api_client_test.dart` | No `POST /portal/proxy-access/switch` (client uses header only) |
| Auth | Sign-in + tenant/gateway config | `POST /portal/auth/login` | `api_client_test.dart` | Forgot/reset password endpoints proposed in backend |
| Auth | Invite registration | `GET/PATCH /public/registration/:token` | — | Deep link token parsing only |
| Auth | Intake | `POST /portal/intake` | — | Questionnaire UI minimal |
| Home | Dashboard cards | appointments, labs, messages, statements | `widget_shell_test.dart` | Booking shortcut stub |
| Visits | Upcoming/past + cancel | `GET /portal/appointments`, `POST /portal/appointments/cancel-request` | — | In-portal booking stepper not fully built |
| Visits | Public booking | `/public/booking/:key/*` | — | `BookingRepository` ready; UI not wired |
| Visits | Telehealth pre-call + join URL | `GET /portal/appointments/:id/telehealth` | — | Native Amazon Chime SDK join not embedded (URL handoff only) |
| Records | Labs + range bar | `GET /portal/lab-results` | `widget_shell_test.dart` | Structured numeric fields depend on backend payload |
| Records | Summaries | `GET /portal/visit-summaries` | — | — |
| Records | Refills | `GET/POST /portal/refill-requests` | — | Active Rx list shape depends on backend |
| Records | Documents upload | `GET/POST /portal/documents/upload` | — | Camera scan flow uses file picker only |
| Records | Share/export/transmit | chart-share, export, bundle, transmit | — | — |
| Messages | Inbox + thread + read | `GET/POST /portal/messages`, `POST .../read` | — | Attachment ID in message payload proposed |
| Billing | Statements + InstaMed | `GET /portal/statements`, `POST /portal/payments/session` | `widget_shell_test.dart` | Payment return/receipt handling minimal |
| Security | PIN + biometrics + idle lock | local (`flutter_secure_storage`, `local_auth`) | `app_lock_test.dart` | User must set PIN in profile (no default PIN) |
| Security | Privacy curtain + FLAG_SECURE | platform channel | — | iOS curtain overlay only (no native blur plugin) |
| Notifications | HIPAA-safe previews | `GET/PATCH /portal/notification-preferences` | — | Push token field may need backend confirmation |
| Theme | Calm Ledger tokens/theme | — | `calm_ledger_theme_test.dart` | Inter via `google_fonts` runtime fetch disabled in tests |

## Verification commands

```bash
rg -i openemr lib/ pubspec.yaml   # expect 0 matches
rg -i stripe lib/ pubspec.yaml    # expect 0 matches
flutter analyze
flutter test
```