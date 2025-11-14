# OpenDota Self-Hosted Instance

This project contains a self-hosted instance of OpenDota for analyzing Dota 2 match data.

## Prerequisites

- **Docker Desktop** installed and running (Windows)
- **Docker Compose** (included with Docker Desktop)
- **Steam API Key** from https://steamcommunity.com/dev/apikey
- **(Optional)** Steam account for replay parsing (must not have Steam Guard enabled)

## Architecture

OpenDota consists of several microservices:

- **PostgreSQL** - Main database for match and player data
- **Cassandra** - NoSQL database for large-scale data storage
- **Redis** - Caching and job queue management
- **Elasticsearch** - Search and analytics engine
- **MinIO** - S3-compatible object storage for match replays
- **Parser** - Java service for parsing Dota 2 replay files
- **Core** - Node.js application with multiple services:
  - Web API (port 5000)
  - Retriever (port 5100) - Fetches data from Steam API
  - Parser queue - Manages replay parsing jobs
  - Workers - Background processing services

## Quick Start

### 1. Configure Environment Variables

Edit `opendota-core/.env` and set your credentials:

```env
STEAM_API_KEY=your_steam_api_key_here
STEAM_USER=your_steam_username  # Optional, for replay parsing
STEAM_PASS=your_steam_password  # Optional, for replay parsing
```

To get a Steam API key:
1. Go to https://steamcommunity.com/dev/apikey
2. Enter a domain name (can be localhost)
3. Copy the generated key

### 2. Start the Services

```powershell
cd opendota-core
docker-compose up -d
```

This will:
- Download all required Docker images
- Start PostgreSQL, Cassandra, Redis, Elasticsearch, MinIO, and Parser
- Initialize the databases
- Start the OpenDota core services

### 3. Access the Application

Once all containers are running:

- **API Endpoint**: http://localhost:5000
- **API Documentation**: http://localhost:5000/api
- **Health Check**: http://localhost:5000/api/health

### 4. Initialize the Database Schema

Get into the core container and run initialization:

```powershell
docker exec -it odota-core bash
```

Inside the container:

```bash
# Install dependencies
npm install

# Create database tables
psql $POSTGRES_URL -f sql/create_tables.sql

# Create Cassandra tables
cqlsh odota-cassandra -f sql/create_tables.cql

# Start the web service
pm2 start ecosystem.config.js --only web
```

## Managing Services

The OpenDota core uses PM2 process manager to run multiple services:

```bash
# Enter the container
docker exec -it odota-core bash

# List all services
pm2 list

# Start all services
pm2 start ecosystem.config.js

# Start specific service
pm2 start ecosystem.config.js --only web
pm2 start ecosystem.config.js --only parser
pm2 start ecosystem.config.js --only retriever

# View logs
pm2 logs web
pm2 logs parser

# Stop services
pm2 stop all
pm2 stop web

# Restart services
pm2 restart web
```

## Available Services

- **web** - Main API server
- **retriever** - Fetches data from Steam API
- **parser** - Processes replay files
- **fullhistory** - Updates player match histories
- **mmr** - Updates player MMR/rankings
- **scanner** - Scans for new matches
- **autoprofiler** - Automatically updates player profiles
- **autofullhistory** - Automatically refreshes player histories
- **autommr** - Automatically updates MMR data

## Using the API

### Get Match Details

```bash
curl http://localhost:5000/api/matches/7503212404
```

### Search for Players

```bash
curl http://localhost:5000/api/search?q=player_name
```

### Get Player Data

```bash
curl http://localhost:5000/api/players/88585077
```

### Request a Parse

You can request a match to be parsed:

```bash
npm run request  # Uses default match ID
# or
curl -X POST http://localhost:5000/api/request/MATCH_ID
```

## Data Collection

### Parsing Replays

To parse replays, you need:
1. Valid STEAM_USER and STEAM_PASS configured
2. The account must not have Steam Guard enabled
3. The parser, retriever, and web services running

```bash
pm2 start ecosystem.config.js --only web,retriever,parser
npm run request  # Request a parse for testing
```

### Fetching Player History

To fetch a player's match history:

```bash
pm2 start ecosystem.config.js --only fullhistory
npm run fullhistory  # Fetches history for a test player
```

## Troubleshooting

### Container won't start

Check logs:
```powershell
docker-compose logs postgres
docker-compose logs cassandra
docker-compose logs core
```

### Database connection errors

Ensure all database containers are healthy:
```powershell
docker ps
docker-compose ps
```

Wait for Cassandra to fully initialize (can take 1-2 minutes on first start).

### Out of memory

Increase Docker Desktop memory allocation:
1. Docker Desktop → Settings → Resources
2. Set Memory to at least 8GB
3. Apply & Restart

### Reset everything

```powershell
# Stop and remove all containers
docker-compose down

# Remove volumes (WARNING: deletes all data)
docker-compose down -v

# Start fresh
docker-compose up -d
```

## Development

### File Changes

Changes made in the host directory are mirrored into the container. The application will auto-reload in development mode.

### Running Tests

```bash
docker exec -it odota-core bash
npm test
```

### Database Access

PostgreSQL:
```bash
docker exec -it odota-postgres psql -U postgres -d yasp
```

Cassandra:
```bash
docker exec -it odota-cassandra cqlsh
```

Redis:
```bash
docker exec -it odota-redis redis-cli
```

## Production Considerations

For production deployment, you should:

1. **Use proper credentials** - Change all default passwords
2. **Enable persistence** - Configure volume mounts for all databases
3. **Set up backups** - Regular database backups
4. **Configure scaling** - Use multiple instances of services
5. **Use a reverse proxy** - Nginx or similar for SSL/load balancing
6. **Monitor resources** - Set up monitoring and alerting
7. **Secure API access** - Implement rate limiting and authentication

## Resources

- [OpenDota Documentation](https://docs.opendota.com/)
- [OpenDota GitHub](https://github.com/odota/core)
- [OpenDota Discord](https://discord.gg/opendota)
- [Steam Web API Documentation](https://steamcommunity.com/dev)

## License

OpenDota is licensed under MIT. See the original repository for details.
