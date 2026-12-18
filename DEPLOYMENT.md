# UPI Guard V2 — Deployment Guide

UPI Guard is a **safe educational fintech simulation**. It does not connect to real UPI or banking rails.

## 1. Local development — Windows

Open PowerShell in the project root:

```powershell
py -3.11 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r backend\requirements.txt
Copy-Item .env.example .env
```

Start MongoDB locally, then:

```powershell
cd backend
python app.py
```

The Flask service serves the frontend as well, so open:

```text
http://localhost:5000/
http://localhost:5000/login.html
http://localhost:5000/admin.html
http://localhost:5000/health
```

For the existing two-process development workflow, the frontend can still be served separately:

```powershell
cd frontend
python -m http.server 8080
```

In that case the frontend automatically uses `http://localhost:5000` as its API.

## 2. MongoDB

Local:

```text
mongodb://localhost:27017/
```

Production should use MongoDB Atlas or another managed MongoDB deployment. Set `MONGO_URI` in the hosting platform. Never commit credentials.

The application creates indexes for transaction IDs, idempotency IDs, timestamps, risk level, status, devices, and security events at startup.

## 3. Environment variables

Required production values:

```text
APP_ENV=production
SECRET_KEY=<long-random-secret>
MONGO_URI=<managed MongoDB URI>
MONGO_DB_NAME=upi_fraud_db
FRONTEND_URL=https://your-domain.example
SESSION_COOKIE_SECURE=true
SESSION_COOKIE_SAMESITE=Lax
PIN_LOCK_MINUTES=15
SOCKETIO_ASYNC_MODE=threading
PORT=<platform supplied port>
```

Do not put real secrets in `.env.example`, GitHub, HTML, JavaScript, or README files.

## 4. Production server

The project uses Flask-SocketIO with the **threading + simple-websocket** mode. This avoids relying on Eventlet and is suitable for the current Flask-SocketIO deployment model.

From `backend/`:

```powershell
gunicorn -w 1 --threads 100 --bind 0.0.0.0:$env:PORT app:app
```

On a Linux hosting platform:

```bash
gunicorn -w 1 --threads 100 --bind 0.0.0.0:$PORT app:app
```

Flask-SocketIO documents Gunicorn threaded workers with `simple-websocket` as a supported WebSocket deployment option. Keep one worker for this simple deployment; scaling Socket.IO horizontally requires sticky sessions plus a message queue such as Redis.

## 5. Recommended deployment architecture — Render

A simple deployment is one Render **Web Service** containing both the Flask API and frontend. This gives the user one URL:

```text
https://your-service.onrender.com/
```

Render web services provide public HTTPS, WebSocket support, custom domains, and require the application to bind to `0.0.0.0` and the platform `PORT`.

Create a Web Service from the repository.

Build command:

```text
pip install -r backend/requirements.txt
```

Start command:

```text
cd backend && gunicorn -w 1 --threads 100 --bind 0.0.0.0:$PORT app:app
```

Set these environment variables in Render:

```text
APP_ENV=production
SECRET_KEY=<generated-long-secret>
MONGO_URI=<MongoDB Atlas connection string>
MONGO_DB_NAME=upi_fraud_db
FRONTEND_URL=https://YOUR-SERVICE.onrender.com
SESSION_COOKIE_SECURE=true
SESSION_COOKIE_SAMESITE=Lax
PIN_LOCK_MINUTES=15
SOCKETIO_ASYNC_MODE=threading
```

After the first deployment, replace `FRONTEND_URL` with the final custom HTTPS domain if you add one.

Health check:

```text
/health
```

Render terminates TLS at its edge and redirects HTTP requests to HTTPS. Custom domains can be added from the service settings.

## 6. MongoDB Atlas

Create a managed MongoDB cluster and database user. Copy the connection string into `MONGO_URI`.

For example:

```text
mongodb+srv://USERNAME:PASSWORD@CLUSTER/upi_fraud_db?retryWrites=true&w=majority
```

Use the hosting platform's secret/environment-variable store. Do not paste this URI into source code.

## 7. CORS

Development allows the local frontend origins listed in `FRONTEND_URL`.

Production is intentionally restricted. For a single-origin deployment, the browser calls `/api/...` on the same HTTPS host and no broad cross-origin allowance is enabled.

For a split deployment, set:

```text
FRONTEND_URL=https://your-frontend.example
```

Never use `*` for authenticated production APIs.

## 8. Socket.IO / WebSockets

The browser connects to the same configured API origin. In production, that is normally the same HTTPS domain.

Events used by the application include:

```text
PAYMENT_SUCCESS
PAYMENT_FAILED
FRAUD_WARNING
TRANSACTION_BLOCKED
NEW_DEVICE
ACCOUNT_LOCKED
SECURITY_ALERT
```

The implementation also preserves the existing:

```text
balance_update
txn_update
notification
connected
join
```

events.

If you later scale to multiple server processes/instances, add sticky sessions and a message queue such as Redis. A single-worker deployment is intentionally used here.

## 9. PWA installation

### Android

1. Open the HTTPS site in Chrome.
2. Choose **Add to Home screen** / **Install app** when offered.
3. Launch UPI Guard from the home screen.

### iPhone

1. Open the HTTPS site in Safari.
2. Tap **Share**.
3. Choose **Add to Home Screen**.
4. Launch UPI Guard from the icon.

The manifest uses standalone display mode. The service worker caches static UI assets only.

## 10. Offline behavior

The service worker never caches authenticated `/api/*` responses, Socket.IO traffic, balances, transaction results, PIN data, or other financial state.

When offline, the UI shows an offline warning. Payments require live backend confirmation and are never queued locally.

## 11. Mobile testing

Test at minimum:

```text
320px  360px  375px  390px  412px  430px
768px  1024px 1280px+
```

Desktop:

- Chrome
- Edge

Android:

- Chrome

iPhone:

- Safari

Verify login, dashboard, payment, PIN verification, PIN change, fraud warning, transaction history, notifications, Security Center, QR camera/manual fallback, admin dashboard, Socket.IO, and PWA installation.

## 12. Troubleshooting

### 502 / service will not start

Check that the server binds to:

```text
0.0.0.0:$PORT
```

and not `localhost` or `127.0.0.1`.

### Socket.IO does not connect

Check:

```text
FRONTEND_URL
SOCKETIO_ASYNC_MODE=threading
```

and confirm the hosting service supports WebSockets.

### MongoDB connection fails

Verify `MONGO_URI`, database-user credentials, network access rules, and the hosting platform's environment variables.

### Browser says CORS blocked

For a split deployment, `FRONTEND_URL` must exactly match the browser origin including scheme and hostname. Do not use `*`.

### PWA does not install

Use HTTPS, confirm `manifest.json` and `sw.js` are reachable, and test in a browser with PWA support. iOS installation is performed through Safari's Share menu.

## 13. Production limitations

This remains a demonstration system. Real production banking/UPI use would additionally require regulated payment integrations, certified authentication infrastructure, secure key management/HSMs, formal threat modeling, independent security testing, privacy/compliance controls, fraud-model governance, monitoring, incident response, and bank/PSP/NPCI integration. None of those real payment rails are connected here.
