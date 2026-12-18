#!/bin/bash
# UPI Guard — Start Script

echo ""
echo "🛡️  UPI Guard — Starting Services"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Check MongoDB
if ! command -v mongod &>/dev/null; then
  echo "⚠️  MongoDB not found. Please install MongoDB first."
  echo "   macOS:  brew install mongodb-community"
  echo "   Ubuntu: sudo apt install mongodb"
fi

# Install Python deps
echo "📦 Installing backend dependencies..."
pip install -r backend/requirements.txt -q

# Train ML model if not exists
if [ ! -f backend/ml_model/model/model.pkl ]; then
  echo "🧠 Training ML fraud detection model..."
  cd backend/ml_model && python train_model.py && cd ../..
fi

# Start Flask backend
echo "🚀 Starting Flask backend on http://localhost:5000"
cd backend && python app.py &
FLASK_PID=$!

# Start frontend server
echo "🌐 Starting frontend on http://localhost:8080"
cd ../frontend && python -m http.server 8080 &
FE_PID=$!

echo ""
echo "✅ App running!"
echo "   Frontend: http://localhost:8080/login.html"
echo "   Admin:    http://localhost:8080/admin.html"
echo "   API:      http://localhost:5000"
echo ""
echo "   Demo users: user1/user123  user2/user456  admin/admin123"
echo ""
echo "Press Ctrl+C to stop..."
trap "kill $FLASK_PID $FE_PID 2>/dev/null; exit" INT
wait
