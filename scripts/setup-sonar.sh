#!/bin/bash

echo "🚀 Setting up SonarQube for local development..."

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker is not running. Please start Docker first."
    exit 1
fi

# Start SonarQube
echo "📦 Starting SonarQube containers..."
docker-compose -f docker-compose.sonar.yml up -d

echo "⏳ Waiting for SonarQube to be ready..."
echo "   This may take a few minutes on first startup..."

# Wait for SonarQube to be ready
timeout=300
elapsed=0
while [ $elapsed -lt $timeout ]; do
    if curl -s http://localhost:9000/api/system/status | grep -q '"status":"UP"'; then
        echo "✅ SonarQube is ready!"
        break
    fi
    sleep 5
    elapsed=$((elapsed + 5))
    echo "   Still waiting... (${elapsed}s)"
done

if [ $elapsed -ge $timeout ]; then
    echo "❌ SonarQube failed to start within $timeout seconds"
    exit 1
fi

echo "🌐 SonarQube is available at: http://localhost:9000"
echo "👤 Default credentials: admin/admin (you'll be prompted to change on first login)"
echo ""
echo "🔍 To run analysis manually:"
echo "   npm run sonar:scan"
echo ""
echo "📋 To run full pre-push check:"
echo "   npm run pre-sonar"
echo ""
echo "🛑 To stop SonarQube:"
echo "   docker-compose -f docker-compose.sonar.yml down"
