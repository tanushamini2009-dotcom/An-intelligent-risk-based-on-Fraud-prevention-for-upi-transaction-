# UPI Guard V2 — Architecture

```text
Browser / PWA
    │
    ├── Responsive HTML/CSS/JS
    ├── Service Worker (static assets only)
    └── Socket.IO client
            │ HTTPS / WSS
            ▼
        Flask + Socket.IO
            │
            ├── Authentication / authorization
            ├── PIN verification + lockout
            ├── Transaction validation
            ├── Hybrid fraud engine
            │      ├── Existing ML model
            │      ├── Behavioral anomaly
            │      ├── Velocity
            │      ├── Device intelligence
            │      ├── Beneficiary intelligence
            │      ├── Location intelligence
            │      └── Account-takeover signals
            ├── Decision engine
            │      ├── LOW → APPROVE
            │      ├── MEDIUM → STEP_UP
            │      ├── HIGH → BLOCK
            │      └── CRITICAL → BLOCK + LOCK
            └── Real-time notifications
                    │
                    ▼
                 MongoDB
```

The Flask service can serve the frontend itself, so the deployed application can use one HTTPS origin.

### Collections

- `users`
- `transactions`
- `fraud_results`
- `security_events`
- `notifications`
- `money_requests`
- `beneficiaries`
- `devices`

### Security principles

- Server-side authorization
- No PIN in localStorage
- No PIN in URLs
- Salted PBKDF2 PIN hashes
- Legacy demo SHA-256 PINs are upgraded after successful verification
- Three failed PIN attempts trigger temporary transaction lock
- Production CORS is restricted
- Sensitive API responses are never cached by the service worker
- Transaction idempotency prevents browser retries from creating duplicate payments
- MongoDB transactions are attempted where supported, with a guarded compensating fallback for local standalone MongoDB
