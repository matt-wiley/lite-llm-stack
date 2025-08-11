#!/bin/bash

# LiteLLM Docker Compose Setup Script

set -e

echo "🚀 Starting LiteLLM with Postgres..."

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker is not running. Please start Docker first."
    exit 1
fi

# Check if docker compose is available
if ! command -v docker compose > /dev/null 2>&1; then
    echo "❌ docker compose is not installed. Please install docker compose first."
    exit 1
fi

# Navigate to the docker directory
cd "$(dirname "$0")"

# Pull the latest images
echo "📦 Pulling Docker images..."
docker compose pull

# Start the services
echo "🔧 Starting services..."
docker compose up -d

# Wait for services to be ready
echo "⏳ Waiting for services to be ready..."
sleep 10

# Check if services are running
if docker compose ps | grep -q "Up"; then
    echo "✅ Services are running!"
    echo ""
    echo "🌐 LiteLLM Proxy is available at: http://localhost:4000"
    echo "🔑 Master Key: sk-1234"
    echo ""
    echo "📊 Check service status:"
    echo "  docker compose ps"
    echo ""
    echo "📝 View logs:"
    echo "  docker compose logs -f litellm"
    echo "  docker compose logs -f postgres"
    echo ""
    echo "🛑 Stop services:"
    echo "  docker compose down"
else
    echo "❌ Failed to start services. Check logs:"
    docker compose logs
    exit 1
fi
