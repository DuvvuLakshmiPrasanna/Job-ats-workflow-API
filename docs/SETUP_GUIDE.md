# Local Development Setup Guide

## Quick Start (5 minutes)

### Prerequisites Check

```bash
# Check Node.js version (should be 16+)
node --version

# Check npm version
npm --version

# Check PostgreSQL is running
psql --version

# Check Redis is running
redis-cli --version
```

### Step 1: Install Dependencies

```bash
cd C:\Users\prasa\OneDrive\Documents\JobATSWorkflowAPI
npm install
```

**Expected Output:**

```
added 480 packages in 26s
```

### Step 2: Configure Environment

```bash
# .env file is already configured for local development
# Review these key settings:

# Database (make sure PostgreSQL is running)
DATABASE_URL=postgresql://postgres:password@localhost:5432/ats_db

# Redis (make sure Redis is running)
REDIS_URL=redis://localhost:6379

# API Port
PORT=3000
```

### Step 3: Start PostgreSQL Database

```bash
# Windows (if installed as service)
# Already running

# Or start manually:
pg_ctl -D "C:\Program Files\PostgreSQL\data" start

# Verify connection
psql -U postgres -d postgres -c "SELECT version();"
```

### Step 4: Start Redis

```bash
# Windows: Start Redis Server (installed from WSL or Docker)
redis-server

# Verify connection
redis-cli ping
# Should respond: PONG
```

### Step 5: Start the API Server

```bash
# Terminal 1
npm run dev

# Expected output:
# ========================================
# ✓ ATS API running on http://localhost:3000
# ========================================
```

### Step 6: Start the Email Worker

```bash
# Terminal 2
npm run worker

# Expected output:
# ========================================
# Email Worker Started
# ========================================
# Listening for email jobs in queue...
```

### Step 7: Test the API

```bash
# Terminal 3
curl http://localhost:3000/health

# Expected response:
# {"status":"ATS API is running","timestamp":"2024-12-14T10:00:00Z","environment":"development"}
```

✅ **You're ready!** The API is now running and ready for testing.

---

## Detailed Setup Instructions

### Windows Setup

#### 1. Install PostgreSQL

```bash
# Download from https://www.postgresql.org/download/windows/

# Run installer, set password for postgres user
# Remember: postgres password = password (from .env)

# Add to PATH if not automatic:
# C:\Program Files\PostgreSQL\15\bin
```

#### 2. Create Database

```bash
# Connect as postgres
psql -U postgres

# Create database
CREATE DATABASE ats_db;
CREATE DATABASE ats_db_test;

# Verify
\l

# Exit
\q
```

#### 3. Install Redis (WSL or Docker)

**Option A: Windows Package**

```bash
# Download from: https://github.com/microsoftarchive/redis/releases
# Extract and add to PATH
# Or use: https://github.com/tporadowski/redis/releases
```

**Option B: WSL (Recommended)**

```bash
wsl
sudo apt-get update
sudo apt-get install redis-server
redis-server
```

**Option C: Docker**

```bash
docker run -d -p 6379:6379 redis:latest
```

#### 4. Verify Services

```bash
# PostgreSQL
psql -U postgres -c "SELECT version();"

# Redis
redis-cli ping
# Should return: PONG
```

---

### Environment Variables Explained

**File:** `.env`

```
# Application
NODE_ENV=development
# Controls logging level and database behavior
# development: verbose logs, auto-sync database
# production: minimal logs, strict mode

PORT=3000
# HTTP server port
# Change if port 3000 is already in use

# Database Connection
DATABASE_URL=postgresql://postgres:password@localhost:5432/ats_db
# Format: postgresql://user:password@host:port/database
# User: postgres (default admin user)
# Password: (what you set during PostgreSQL install)
# Host: localhost (local machine)
# Port: 5432 (default PostgreSQL port)
# Database: ats_db (created in setup)

# Redis Queue
REDIS_URL=redis://localhost:6379
# Format: redis://host:port
# Default: localhost:6379

# Authentication
JWT_SECRET=dev_jwt_secret_key_123456789
# Secret key for signing JWT tokens
# IMPORTANT: Change in production!
# Generate random: node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"

# Email Service
SENDGRID_API_KEY=SG.test_key_123456789
# SendGrid API key for email sending
# Get from: https://sendgrid.com/
# In development, test key doesn't send real emails

SENDGRID_FROM_EMAIL=noreply@ats-system.com
# Sender email address for all emails

# Workers
WORKER_CONCURRENCY=5
# Number of parallel email jobs to process
# Increase for high-volume systems
```

---

## Common Issues & Solutions

### Issue: Database Connection Refused

```
Error: connect ECONNREFUSED 127.0.0.1:5432
```

**Solution:**

```bash
# 1. Check if PostgreSQL is running
psql -U postgres

# 2. Start PostgreSQL if not running
pg_ctl -D "C:\Program Files\PostgreSQL\data" start

# 3. Check DATABASE_URL in .env
# Should be: postgresql://postgres:password@localhost:5432/ats_db

# 4. Verify database exists
psql -U postgres -l
```

### Issue: Redis Connection Refused

```
Error: Error: connect ECONNREFUSED 127.0.0.1:6379
```

**Solution:**

```bash
# 1. Check if Redis is running
redis-cli ping

# 2. Start Redis
redis-server

# 3. Check REDIS_URL in .env
# Should be: redis://localhost:6379

# 4. Test connection
redis-cli
> PING
> exit
```

### Issue: Port 3000 Already in Use

```
Error: listen EADDRINUSE: address already in use :::3000
```

**Solution:**

```bash
# Find process using port 3000
netstat -ano | findstr :3000

# Kill the process (replace PID)
taskkill /PID 12345 /F

# Or use different port
# Edit .env: PORT=3001
```

### Issue: npm Install Fails

```
npm ERR! code E401 Unauthorized
```

**Solution:**

```bash
# Clear npm cache
npm cache clean --force

# Retry install
npm install
```

---

## Development Workflow

### 1. Start Services

```bash
# Terminal 1: PostgreSQL
# (runs as Windows service, usually auto-start)

# Terminal 2: Redis
redis-server

# Terminal 3: Node API
npm run dev

# Terminal 4: Email Worker
npm run worker
```

### 2. Test API

```bash
# Use Postman or curl

# Health check
curl http://localhost:3000/health

# Register candidate
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "candidate@example.com",
    "password": "testPass123",
    "firstName": "John",
    "lastName": "Doe",
    "role": "candidate"
  }'
```

### 3. Monitor Logs

```bash
# API logs (Terminal 3)
# Shows incoming requests, database operations, errors

# Worker logs (Terminal 4)
# Shows email processing:
# ✓ Email sent successfully: job_123
# ✓ Job job_123 completed
```

### 4. Debug Issues

```javascript
// Add console logs to code
console.log("Debug message:", variable);

// Check logs in terminal where npm run dev is running

// Use debugger
// Add 'debugger;' statement and run:
// node --inspect src/server.js
```

---

## Running Tests

### Unit Tests

```bash
# Run all tests
npm test

# Run specific test file
npm test -- stateMachine.test.js

# Watch mode (re-run on file changes)
npm run test:watch
```

### Expected Output

```
PASS  tests/unit/stateMachine.test.js
PASS  tests/unit/rbac.test.js

Tests:       8 passed, 8 total
Snapshots:   0 total
Time:        2.5s
```

---

## Database Management

### View Data

```bash
# Connect to database
psql -U postgres -d ats_db

# View tables
\dt

# View users
SELECT * FROM "Users";

# View jobs
SELECT * FROM "Jobs";

# View applications
SELECT * FROM "Applications";

# Exit
\q
```

### Reset Database (Development)

```bash
# Drop and recreate database
psql -U postgres

DROP DATABASE ats_db;
CREATE DATABASE ats_db;

\q

# Restart API (auto-syncs schema)
npm run dev
```

### Backup Database

```bash
# Backup
pg_dump -U postgres ats_db > backup.sql

# Restore
psql -U postgres -d ats_db < backup.sql
```

---

## Redis Management

### Check Queue Status

```bash
# Connect to Redis
redis-cli

# View all keys
KEYS *

# Check queue depth
LLEN email-notifications

# View job details
HGETALL job:1

# Clear all data (development only!)
FLUSHALL

# Exit
exit
```

---

## VSCode Setup (Optional)

### Recommended Extensions

```
1. REST Client (by Huachao Mao)
   - Send HTTP requests directly from VS Code

2. PostgreSQL (by Chris Codes)
   - Query PostgreSQL directly from VS Code

3. Redis (by Cody Sweeney)
   - Browse Redis keys from VS Code

4. Thunder Client (by Ranga Vadhineni)
   - Alternative to Postman
```

### Launch Configuration

Create `.vscode/launch.json`:

```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "type": "node",
      "request": "launch",
      "name": "ATS API",
      "program": "${workspaceFolder}/src/server.js",
      "restart": true,
      "console": "integratedTerminal"
    },
    {
      "type": "node",
      "request": "launch",
      "name": "Email Worker",
      "program": "${workspaceFolder}/src/workers/startWorker.js",
      "console": "integratedTerminal"
    }
  ]
}
```

---

## API Testing with cURL

### 1. Register & Login

```bash
# Register candidate
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "john@example.com",
    "password": "testPass123",
    "firstName": "John",
    "lastName": "Doe",
    "role": "candidate"
  }'

# Response contains token
# Save it: TOKEN="eyJhbGc..."

# Login
curl -X POST http://localhost:3000/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "john@example.com",
    "password": "testPass123"
  }'
```

### 2. Create & Get Jobs

```bash
# Get all jobs
curl http://localhost:3000/jobs

# Get specific job
curl http://localhost:3000/jobs/{jobId}
```

### 3. Submit Application

```bash
curl -X POST http://localhost:3000/applications/submit \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "jobId": "{jobId}",
    "resumeUrl": "https://example.com/resume.pdf",
    "coverLetter": "I am interested in this position"
  }'
```

---

## Next Steps

✅ Complete local setup
✅ Run tests
✅ Test APIs with Postman/cURL
✅ Review code in src/ directory
✅ Make modifications as needed
✅ Prepare for submission

---

**Setup Guide Version:** 1.0.0
**Last Updated:** December 14, 2024
**Status:** Complete
