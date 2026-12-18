# 🛡️ UPI Guard — Production Fintech PWA

AI-powered UPI payment simulation with real-time fraud detection. Built with Flask + SocketIO + MongoDB + ML (Random Forest), delivered as a mobile-first Progressive Web App.

---

## 🏗️ Architecture

```
upi-fintech/
├── backend/
│   ├── app.py                    # Flask + SocketIO + all REST APIs
│   └── ml_model/
│       ├── __init__.py
│       ├── predictor.py          # ML inference engine
│       ├── train_model.py        # Model training pipeline
│       ├── generate_dataset.py   # Synthetic dataset generator
│       └── model/                # Generated after training
│           ├── model.pkl
│           ├── scaler.pkl
│           └── metrics.json
├── frontend/
│   ├── login.html                # Authentication page
│   ├── app.html                  # Main PWA (Home/Scan/History/Profile)
│   ├── admin.html                # Admin dashboard
│   ├── manifest.json             # PWA manifest
│   └── sw.js                     # Service Worker (offline support)
├── start.sh                      # One-command startup
└── README.md
```

---

## ⚡ Quick Start

### Prerequisites
- Python 3.9+
- MongoDB (running on localhost:27017)
- A modern browser

### 1. Start everything
```bash
chmod +x start.sh && ./start.sh
```

### 2. Open in browser
| URL | Purpose |
|-----|---------|
| http://localhost:8080/login.html | User login |
| http://localhost:8080/admin.html | Admin panel |
| http://localhost:5000/health | API health check |

### 3. Demo credentials
| User | Password | Role | UPI ID |
|------|----------|------|--------|
| user1 | user123 | User | arjun@okaxis |
| user2 | user456 | User | priya@ybl |
| admin | admin123 | Admin | — |

### 4. Default UPI PIN: `1234` (user1), `5678` (user2)

---

## 📱 PWA Features

| Feature | Status |
|---------|--------|
| Add to Home Screen | ✅ |
| Offline Support (Service Worker) | ✅ |
| Push Notifications | ✅ |
| Mobile-first UI | ✅ |
| Bottom Navigation | ✅ |
| Dark Mode | ✅ Always-on dark |

---

## 🔌 REST API Reference

### Auth
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/login` | Login with username/password |
| POST | `/api/logout` | End session |
| GET | `/api/session` | Check current session |

### User
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/balance` | Get current balance & UPI ID |
| GET | `/api/profile` | Get user profile |
| PUT | `/api/profile` | Update profile |
| POST | `/api/set-pin` | Set/change UPI PIN |
| POST | `/api/verify-pin` | Verify UPI PIN |

### Transactions
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/transaction` | Send money (with PIN + fraud check) |
| GET | `/api/transactions` | Transaction history |
| POST | `/api/request-money` | Request money from a UPI ID |
| GET | `/api/requests` | Get sent/received money requests |

### AI Fraud Detection
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/fraud-detection` | Standalone fraud risk check |

### Notifications
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/notifications` | Get notifications + unread count |
| POST | `/api/notifications/read` | Mark all as read |

### Admin
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/admin/data` | Full dashboard stats + charts data |
| GET | `/api/admin/users` | All users |
| POST | `/api/admin/block-user` | Suspend a user |
| POST | `/api/admin/unblock-user` | Reinstate a user |
| POST | `/api/admin/reverse-transaction` | Reverse & refund a transaction |
| GET | `/api/admin/fraud-logs` | ML fraud detection audit logs |

---

## ⚡ WebSocket Events (Flask-SocketIO)

| Event | Direction | Payload |
|-------|-----------|---------|
| `connected` | Server → Client | `{status, room}` |
| `balance_update` | Server → Client | `{balance}` |
| `txn_update` | Server → Client | Transaction object |
| `notification` | Server → Client | `{title, body, type}` |
| `join` | Client → Server | `{room}` |

---

## 🧠 AI Fraud Detection

### Features Used
| Feature | Description |
|---------|-------------|
| `amount` | Transaction value (INR) |
| `hour_of_day` | Hour 0–23 |
| `transaction_freq` | Transactions in last 1 hour |
| `location_risk` | Risk score: 1=major city, 2=other, 3=unknown/international |
| `device_risk` | 0=mobile, 1=desktop/unknown |

### Risk Levels
| Level | Score Range | Action |
|-------|-------------|--------|
| LOW | 0–30% | ✅ Approved |
| MEDIUM | 30–60% | ⚠️ Flagged + approved |
| HIGH | 60–100% | 🚫 Blocked |

### Models Trained
- Logistic Regression (baseline)
- Random Forest (100 estimators, class-weighted)
- Best model selected by AUC-ROC score
- Serialized as `model.pkl` + `scaler.pkl`

---

## 🔐 Security Features

- Session-based authentication (Flask)
- UPI PIN required for every payment (SHA-256 hashed)
- Real-time ML fraud scoring per transaction
- High-risk transactions auto-blocked
- Admin can suspend users and reverse transactions
- CORS configured for allowed origins

---

## 🎯 Payment Flow

```
User enters amount + UPI ID
        ↓
Pre-check: balance, daily limit, self-send guard
        ↓
UPI PIN entry (4-digit)
        ↓
ML Fraud Detection (risk score computed)
        ↓
HIGH risk? → BLOCK transaction
        ↓
LOW/MEDIUM → Process payment
    ├── Debit sender balance
    ├── Credit receiver balance (if registered)
    ├── Persist transaction record
    ├── Emit real-time WS events
    └── Push notifications to both parties
```


## Security additions
- Registration verification by email/SMS OTP.
- OTP-based password and UPI PIN recovery.
- Privacy-conscious simulated device IDs and new-device login alerts.
- Fraud investigation view showing risk reasons and security signals.
- Admin Security & Audit dashboard for authentication, device, lock, and fraud events.
- Educational simulation only; no real UPI or banking rails.
