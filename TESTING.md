# Testing OpenDota - Step by Step

## Current Status ❌
Docker Desktop is not running. We need to start it first.

## Step 1: Start Docker Desktop

1. Open **Docker Desktop** from your Start menu
2. Wait for Docker to fully start (you'll see "Docker Desktop is running" in the system tray)
3. This may take 1-2 minutes

## Step 2: Verify Docker is Running

Run this command to verify:
```powershell
docker info
```

You should see server information without errors.

## Step 3: Start OpenDota Services

Run:
```powershell
cd c:\Projects\dota-analyzer
docker-compose up -d
```

This will:
- Download all required Docker images (first time only - may take 10-20 minutes)
- Start PostgreSQL, Cassandra, Redis, Elasticsearch, MinIO, Parser, and Core services
- Create persistent volumes for data storage

## Step 4: Check Service Status

Wait 2-3 minutes for all services to initialize, then check:
```powershell
docker-compose ps
```

You should see all services running and healthy.

## Step 5: View Logs

To monitor startup progress:
```powershell
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f cassandra
docker-compose logs -f postgres
docker-compose logs -f core
```

Press `Ctrl+C` to stop viewing logs.

## Step 6: Initialize Database

Once all services are healthy:
```powershell
# Enter the core container
docker exec -it odota-core bash
```

Inside the container:
```bash
# Install dependencies
npm install

# Create PostgreSQL tables
psql $POSTGRES_URL -f sql/create_tables.sql

# Create Cassandra keyspace and tables
cqlsh odota-cassandra -f sql/create_tables.cql

# Start the web service
pm2 start ecosystem.config.js --only web

# Check service status
pm2 list

# View logs
pm2 logs web
```

## Step 7: Test the API

Open a browser or use curl:
```powershell
# Test health endpoint
curl http://localhost:5000/api/health

# Or in browser
start http://localhost:5000/api
```

## Step 8: Try API Calls

```powershell
# Get heroes list
curl http://localhost:5000/api/heroes

# Get constants
curl http://localhost:5000/api/constants/heroes

# Search for a player (note: requires data)
curl "http://localhost:5000/api/search?q=dendi"
```

## Troubleshooting

### Services won't start
```powershell
# View detailed logs
docker-compose logs

# Restart a specific service
docker-compose restart postgres
docker-compose restart cassandra
```

### Cassandra takes long to start
This is normal. Cassandra can take 2-3 minutes to initialize on first startup.

### Port already in use
```powershell
# Check what's using port 5000
netstat -ano | findstr :5000

# Stop the process or change the port in docker-compose.yml
```

### Reset everything
```powershell
# Stop and remove containers (keeps data)
docker-compose down

# Stop and remove everything including data
docker-compose down -v

# Start fresh
docker-compose up -d
```

## Next Steps After Successful Setup

1. Configure Steam API credentials in `opendota-core/.env`
2. Start additional services:
   ```bash
   pm2 start ecosystem.config.js --only retriever,parser,fullhistory
   ```
3. Request a match parse to test functionality
4. Check out `API_EXAMPLES.md` for more API examples

## Quick Reference Commands

```powershell
# Start services
docker-compose up -d

# Stop services
docker-compose down

# View status
docker-compose ps

# View logs
docker-compose logs -f

# Restart service
docker-compose restart <service-name>

# Enter core container
docker exec -it odota-core bash

# Execute command in container
docker exec -it odota-core npm install
```

---

**Let me know when Docker Desktop is running and I'll help you continue with the setup!**
