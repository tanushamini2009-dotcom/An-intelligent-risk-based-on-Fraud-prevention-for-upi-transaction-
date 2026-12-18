Write-Host ""
Write-Host "UPI Guard V2 - starting local development"
Write-Host "----------------------------------------"
if (-not (Test-Path ".venv")) {
  py -3.11 -m venv .venv
}
. .\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r backend\requirements.txt
if (-not (Test-Path ".env")) { Copy-Item .env.example .env }
Write-Host "Start MongoDB, then launching Flask on http://localhost:5000"
Set-Location backend
python app.py
