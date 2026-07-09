#!/bin/bash
clear
echo "======================================================"
echo "🚀 Starting VendorBridge ERP Servers..."
echo "======================================================"

# Determine the directory where this script is located
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$DIR/vendorbridge"

# Kill any existing processes on port 8080 and 5001 to prevent errors
echo "🧹 Cleaning up existing processes on ports 8080 and 5001..."
kill -9 $(lsof -t -i:8080) >/dev/null 2>&1
kill -9 $(lsof -t -i:5001) >/dev/null 2>&1

# Start the Backend Server (Port 5001)
echo "📦 Starting Backend Server on http://127.0.0.1:5001 ..."
cd backend
npm run dev > backend.log 2>&1 &
BACKEND_PID=$!
cd ..

# Start the Frontend Server (Port 8080)
echo "💻 Starting Frontend Website on http://127.0.0.1:8080 ..."
python3 -m http.server 8080 > frontend.log 2>&1 &
FRONTEND_PID=$!

echo "======================================================"
echo "✅ Servers started successfully!"
echo "------------------------------------------------------"
echo "Frontend UI Website:     http://127.0.0.1:8080"
echo "Backend API Server:      http://127.0.0.1:5001"
echo "Swagger API Docs:        http://127.0.0.1:5001/api-docs"
echo "======================================================"
echo "🌐 Opening website in your default browser..."
echo "⚠️  Keep this Terminal window open to run the servers."
echo "❌ Press Ctrl + C in this terminal to stop the servers."
echo "======================================================"

# Wait a moment for servers to initialize
sleep 2

# Open the website in the browser automatically
open http://127.0.0.1:8080

# Handle shutdown gracefully
cleanup() {
    echo -e "\n🛑 Stopping servers..."
    kill $BACKEND_PID $FRONTEND_PID >/dev/null 2>&1
    exit 0
}

trap cleanup INT TERM EXIT

# Wait for background processes
wait
