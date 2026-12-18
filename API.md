# UPI Guard V2 — API

## Authentication

- `POST /api/register` — create a user-only educational simulation account; assigns a generated `username@upiguard` demo UPI ID and ₹10,000 starting demo balance
- `POST /api/login`
- `POST /api/logout`
- `GET /api/session`

## User

- `GET /api/balance`
- `GET /api/profile`
- `PUT /api/profile`
- `POST /api/verify-pin`
- `POST /api/set-pin`
- `GET /api/security-center`

## Payments

- `POST /api/transaction`
- `GET /api/transactions`
- `POST /api/request-money`
- `GET /api/requests`
- `POST /api/requests/respond`
- `POST /api/fraud-detection`
- `GET /api/stats`
- `GET /api/contacts`
- `GET /api/daily-spend`

## Notifications

- `GET /api/notifications`
- `POST /api/notifications/read`

## Admin

- `GET /api/admin/data`
- `GET /api/admin/users`
- `POST /api/admin/block-user`
- `POST /api/admin/unblock-user`
- `POST /api/admin/reverse-transaction`
- `GET /api/admin/fraud-logs`
- `GET /api/admin/security-events`
- `POST /api/admin/fraud-simulation`

Every admin endpoint checks the server-side session role.


### Registration OTP
- `POST /api/register` starts a verified registration and sends a 6-digit OTP through the selected `otp_channel` (`email` or `sms`).
- `POST /api/register/verify` verifies the OTP and creates the simulated user only after successful verification.
- OTPs expire after 5 minutes, allow 5 attempts, and have a 60-second resend cooldown by default.
- Email delivery uses SMTP; SMS delivery uses Twilio when configured.


### Recovery & investigation endpoints
- `POST /api/recovery/start` — start OTP-based password/PIN recovery.
- `POST /api/recovery/verify` — verify recovery OTP and set the new password/PIN.
- `GET /api/fraud/investigation/<txn_id>` — explain a user's/admin's flagged transaction.
- `GET /api/admin/security-overview` — admin security/audit metrics and recent events.
