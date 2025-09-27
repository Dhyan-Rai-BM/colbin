#!/bin/bash

# Colbin Recruitment Platform - Local Development Setup
echo "🚀 Starting Colbin Recruitment Platform (Local Development)..."

# Check if Node.js is installed
if ! command -v node &> /dev/null; then
    echo "❌ Node.js is not installed. Please install Node.js 18+ first."
    echo "   Download from: https://nodejs.org/"
    exit 1
fi

# Check Node.js version
NODE_VERSION=$(node --version | cut -d'v' -f2 | cut -d'.' -f1)
if [ "$NODE_VERSION" -lt 18 ]; then
    echo "❌ Node.js version 18+ is required. Current version: $(node --version)"
    exit 1
fi

echo "✅ Node.js version: $(node --version)"

# Check if PostgreSQL is installed
if ! command -v psql &> /dev/null; then
    echo "⚠️  PostgreSQL is not installed or not in PATH."
    echo "   Please install PostgreSQL 15+ or use Docker for the database."
    echo "   Download from: https://www.postgresql.org/download/"
    echo ""
    echo "   Alternatively, you can start just the database with Docker:"
    echo "   docker run --name colbin-postgres -e POSTGRES_DB=colbin_recruitment -e POSTGRES_USER=colbin_user -e POSTGRES_PASSWORD=colbin_password -p 5432:5432 -d postgres:15-alpine"
    echo ""
    read -p "Do you want to continue with database setup? (y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Install backend dependencies
echo "📦 Installing backend dependencies..."
cd backend
if [ ! -d "node_modules" ]; then
    npm install
fi

# Install frontend dependencies
echo "📦 Installing frontend dependencies..."
cd ../frontend
if [ ! -d "node_modules" ]; then
    npm install
fi

# Copy environment files if they don't exist
cd ../backend
if [ ! -f ".env" ]; then
    echo "📝 Creating backend environment file..."
    cp env.example .env
    echo "   Please update .env file with your database credentials"
fi

cd ../frontend
if [ ! -f ".env" ]; then
    echo "📝 Creating frontend environment file..."
    cp env.example .env
fi

cd ..

echo ""
echo "🎉 Setup complete! Next steps:"
echo ""
echo "1. Start the database (if using local PostgreSQL):"
echo "   Make sure PostgreSQL is running on localhost:5432"
echo "   Database: colbin_recruitment"
echo "   User: colbin_user"
echo "   Password: colbin_password"
echo ""
echo "2. Start the backend:"
echo "   cd backend && npm run dev"
echo ""
echo "3. Start the frontend (in a new terminal):"
echo "   cd frontend && npm run dev"
echo ""
echo "4. Access the application:"
echo "   Frontend: http://localhost:3000"
echo "   Backend: http://localhost:3001"
echo ""
echo "🔧 Or use Docker for database only:"
echo "   docker run --name colbin-postgres -e POSTGRES_DB=colbin_recruitment -e POSTGRES_USER=colbin_user -e POSTGRES_PASSWORD=colbin_password -p 5432:5432 -d postgres:15-alpine"

