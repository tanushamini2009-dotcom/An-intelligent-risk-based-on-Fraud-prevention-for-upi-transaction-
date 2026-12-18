# UPI Guard V2 — ML Model

The project retains the existing serialized Random Forest model for backward compatibility.

## Existing serialized model features

```text
amount
hour_of_day
transaction_freq
location_risk
device_risk
```

Artifacts:

```text
backend/ml_model/model/model.pkl
backend/ml_model/model/scaler.pkl
backend/ml_model/model/metrics.json
backend/ml_model/model/feature_metadata.json
```

## V2 hybrid risk engine

The ML probability is combined server-side with:

- amount deviation from the user's baseline
- rolling transaction velocity
- new/known device
- new/known beneficiary
- location change
- PIN security signals
- account-takeover pattern

The final normalized score is 0–100:

```text
0–30    LOW
31–60   MEDIUM
61–80   HIGH
81–100  CRITICAL
```

Decision mapping:

```text
LOW       → APPROVE
MEDIUM    → STEP_UP
HIGH      → BLOCK
CRITICAL  → BLOCK + temporary lock
```

The engine also stores human-readable risk reasons for explainability.

## Current model evaluation artifact

The existing saved model evaluated against the supplied synthetic dataset has:

- Accuracy: 0.999
- Precision: 0.9901
- Recall: 1.0000
- F1: 0.9950
- ROC-AUC: 1.0000

These numbers are from synthetic data and should not be interpreted as real-world fraud performance.

## Retraining

From `backend/ml_model`:

```powershell
python train_model.py
```

The training script performs a stratified train/test split, class-weighted Logistic Regression and Random Forest comparison, ROC-AUC model selection, classification metrics, and confusion-matrix reporting.

For real deployment, model validation should use temporally separated and representative production-like data, not only synthetic data.
