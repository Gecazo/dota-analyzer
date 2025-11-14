# Quick Start Guide

## 1. Set Your Steam API Key

Before starting, you need to configure your Steam API credentials:

1. Get a Steam API key from: https://steamcommunity.com/dev/apikey
2. Edit `opendota-core/.env` and replace:
   - `YOUR_STEAM_API_KEY_HERE` with your actual Steam API key

**Optional:** If you want to parse replay files, you also need:
- A Steam account without Steam Guard enabled
- Replace `YOUR_STEAM_USERNAME_HERE` and `YOUR_STEAM_PASSWORD_HERE` in `.env`

## 2. Start OpenDota

```powershell
cd opendota-core
docker-compose up -d
```

Wait 2-3 minutes for all services to start, especially Cassandra.

## 3. Initialize Databases

```powershell
# Get into the container
docker exec -it odota-core bash

# Inside the container, run:
npm install
psql $POSTGRES_URL -f sql/create_tables.sql
pm2 start ecosystem.config.js --only web
```

## 4. Test the API

Open your browser to: http://localhost:5000/api

Or test with curl:
```powershell
curl http://localhost:5000/api/health
```

## Next Steps

- Read the full `README.md` for detailed documentation
- Start additional services with PM2 as needed
- Configure replay parsing if you need that functionality

## Stop the Services

```powershell
docker-compose down
```
