# UPI Guard V2 — Security Notes

This project is an educational simulation and is not connected to real banking rails.

## PIN

The PIN is accepted only over the request body and is never returned, logged, stored in browser localStorage, or placed in URL parameters.

PINs are stored using salted PBKDF2-SHA256. Existing demo SHA-256 hashes are accepted for backward compatibility and upgraded after successful verification.

Three consecutive failures temporarily lock PIN transactions.

## Transactions

The server validates:

- receiver
- amount
- daily limit
- balance
- self-transfer
- account state
- PIN
- fraud decision

The frontend cannot approve a transaction.

Transaction IDs and client idempotency IDs are unique. MongoDB transactions are used when the deployment supports them.

## Browser storage

Only non-sensitive UI/session hints are stored in localStorage. PINs and authentication secrets are not stored there.

## PWA

The service worker caches static HTML/JS/images/icons only. `/api/*`, health checks, and Socket.IO requests are network-only.

## Simulation boundary

No real UPI/bank/payment API is connected.


## Registration verification
New accounts are not inserted into the users collection until email or mobile OTP verification succeeds. OTP values are never persisted in plaintext; only an HMAC-derived hash is stored. OTPs expire after a short window and have a limited number of verification attempts and resend cooldown. Configure SMTP or Twilio credentials through environment variables; never commit them to source control.
