#!/bin/bash

# Colbin Recruitment Platform - Quick Start Script
echo "🚀 Starting Colbin Recruitment Platform..."

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker first."
    exit 1
fi

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
    echo "❌ Docker Compose is not installed. Please install Docker Compose first."
    exit 1
fi

# Set environment
export COMPOSE_PROJECT_NAME=colbin

# Function to check if port is available
check_port() {
    local port=$1
    if lsof -Pi :$port -sTCP:LISTEN -t >/dev/null 2>&1; then
        echo "⚠️  Port $port is already in use. Please free up the port or modify the docker-compose.yml file."
        exit 1
    fi
}

# Check if ports are available
echo "🔍 Checking port availability..."
check_port 3000
check_port 3001
check_port 5432

# Stop any existing containers
echo "🛑 Stopping any existing containers..."
docker-compose down 2>/dev/null || docker compose down 2>/dev/null || true

# Remove any existing volumes (optional - uncomment if you want fresh data)
# echo "🗑️  Removing existing volumes..."
# docker volume rm colbin_postgres_data 2>/dev/null || true

# Build and start services
echo "🏗️  Building and starting services..."
if docker compose version &> /dev/null; then
    docker compose up --build -d
else
    docker-compose up --build -d
fi

# Wait for services to be ready
echo "⏳ Waiting for services to be ready..."
sleep 10

# Check if services are running
echo "🔍 Checking service health..."

# Check PostgreSQL
if docker exec colbin-postgres pg_isready -U colbin_user -d colbin_recruitment >/dev/null 2>&1; then
    echo "✅ PostgreSQL is ready"
else
    echo "❌ PostgreSQL is not ready"
    docker logs colbin-postgres
    exit 1
fi

# Check Backend
max_attempts=30
attempt=1
while [ $attempt -le $max_attempts ]; do
    if curl -f http://localhost:3001/health >/dev/null 2>&1; then
        echo "✅ Backend API is ready"
        break
    fi
    echo "⏳ Waiting for backend API... (attempt $attempt/$max_attempts)"
    sleep 2
    attempt=$((attempt + 1))
done

if [ $attempt -gt $max_attempts ]; then
    echo "❌ Backend API is not ready after $max_attempts attempts"
    docker logs colbin-backend
    exit 1
fi

# Check Frontend
max_attempts=30
attempt=1
while [ $attempt -le $max_attempts ]; do
    if curl -f http://localhost:3000 >/dev/null 2>&1; then
        echo "✅ Frontend is ready"
        break
    fi
    echo "⏳ Waiting for frontend... (attempt $attempt/$max_attempts)"
    sleep 2
    attempt=$((attempt + 1))
done

if [ $attempt -gt $max_attempts ]; then
    echo "❌ Frontend is not ready after $max_attempts attempts"
    docker logs colbin-frontend
    exit 1
fi

echo ""
echo "🎉 Colbin Recruitment Platform is now running!"
echo ""
echo "📊 Application URLs:"
echo "   Frontend: http://localhost:3000"
echo "   Backend API: http://localhost:3001"
echo "   API Health: http://localhost:3001/health"
echo ""
echo "🗄️  Database:"
echo "   Host: localhost:5432"
echo "   Database: colbin_recruitment"
echo "   Username: colbin_user"
echo "   Password: colbin_password"
echo ""
echo "📋 Useful commands:"
echo "   View logs: docker logs colbin-frontend | colbin-backend | colbin-postgres"
echo "   Stop services: docker-compose down"
echo "   Restart services: docker-compose restart"
echo ""
echo "🔧 Development mode:"
echo "   For development with hot reload: docker-compose -f docker-compose.dev.yml up --build"
echo ""
echo "✨ Ready to start recruiting! Visit http://localhost:3000 to begin."

