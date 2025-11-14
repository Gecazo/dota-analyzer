# OpenDota API Examples

This guide shows common API calls you can make to your self-hosted OpenDota instance.

Base URL: `http://localhost:5000/api`

## Health & Status

### Check API Health
```bash
curl http://localhost:5000/api/health
```

### Get Service Status
```bash
curl http://localhost:5000/api/status
```

## Matches

### Get Match Details
```bash
curl http://localhost:5000/api/matches/{match_id}
```

Example:
```bash
curl http://localhost:5000/api/matches/7503212404
```

### Request Match Parse
```bash
curl -X POST http://localhost:5000/api/request/{match_id}
```

## Players

### Get Player Data
```bash
curl http://localhost:5000/api/players/{account_id}
```

Example (Dendi):
```bash
curl http://localhost:5000/api/players/70388657
```

### Get Player Win/Loss
```bash
curl http://localhost:5000/api/players/{account_id}/wl
```

### Get Player Recent Matches
```bash
curl http://localhost:5000/api/players/{account_id}/recentMatches
```

### Get Player Heroes
```bash
curl http://localhost:5000/api/players/{account_id}/heroes
```

### Get Player Peers (Common Teammates)
```bash
curl http://localhost:5000/api/players/{account_id}/peers
```

### Get Player Matches
```bash
curl http://localhost:5000/api/players/{account_id}/matches
```

With filters:
```bash
curl "http://localhost:5000/api/players/{account_id}/matches?limit=20&hero_id=1"
```

## Search

### Search for Players
```bash
curl "http://localhost:5000/api/search?q=player_name"
```

Example:
```bash
curl "http://localhost:5000/api/search?q=dendi"
```

## Heroes

### Get All Heroes
```bash
curl http://localhost:5000/api/heroes
```

### Get Hero Stats
```bash
curl http://localhost:5000/api/heroStats
```

### Get Hero Matchups
```bash
curl http://localhost:5000/api/heroes/{hero_id}/matchups
```

## Rankings

### Get Player Rankings
```bash
curl http://localhost:5000/api/rankings?hero_id={hero_id}
```

## Pro Players & Teams

### Get Pro Players
```bash
curl http://localhost:5000/api/proPlayers
```

### Get Pro Matches
```bash
curl http://localhost:5000/api/proMatches
```

### Get Teams
```bash
curl http://localhost:5000/api/teams
```

### Get Team Details
```bash
curl http://localhost:5000/api/teams/{team_id}
```

## Constants

### Get Game Constants
```bash
curl http://localhost:5000/api/constants/{resource}
```

Available resources:
- heroes
- items
- abilities
- game_mode
- lobby_type
- region
- patch

Example:
```bash
curl http://localhost:5000/api/constants/heroes
curl http://localhost:5000/api/constants/items
```

## Distributions

### Get MMR Distribution
```bash
curl http://localhost:5000/api/distributions
```

## Records

### Get Records
```bash
curl http://localhost:5000/api/records/{field}
```

Example:
```bash
curl http://localhost:5000/api/records/kills
curl http://localhost:5000/api/records/gold_per_min
```

## Live Games

### Get Live Games
```bash
curl http://localhost:5000/api/live
```

## PowerShell Examples

If you prefer PowerShell:

```powershell
# Get match details
Invoke-RestMethod -Uri "http://localhost:5000/api/matches/7503212404"

# Search for players
Invoke-RestMethod -Uri "http://localhost:5000/api/search?q=dendi"

# Get player data
Invoke-RestMethod -Uri "http://localhost:5000/api/players/70388657"

# Get all heroes
Invoke-RestMethod -Uri "http://localhost:5000/api/heroes"

# Request a parse
Invoke-RestMethod -Method Post -Uri "http://localhost:5000/api/request/7503212404"
```

## Advanced Queries

### Filter Player Matches
```bash
# By hero
curl "http://localhost:5000/api/players/{account_id}/matches?hero_id=1"

# By date range
curl "http://localhost:5000/api/players/{account_id}/matches?date=30"

# By game mode
curl "http://localhost:5000/api/players/{account_id}/matches?game_mode=1"

# Combine filters
curl "http://localhost:5000/api/players/{account_id}/matches?hero_id=1&limit=10&game_mode=2"
```

### Pagination
```bash
# Limit results
curl "http://localhost:5000/api/players/{account_id}/matches?limit=20"

# Offset for pagination
curl "http://localhost:5000/api/players/{account_id}/matches?limit=20&offset=20"
```

## Response Format

All responses are in JSON format. Example response for a player:

```json
{
  "tracked_until": null,
  "solo_competitive_rank": 7000,
  "competitive_rank": 7000,
  "rank_tier": 80,
  "leaderboard_rank": 100,
  "mmr_estimate": {
    "estimate": 7000
  },
  "profile": {
    "account_id": 70388657,
    "personaname": "Dendi",
    "name": null,
    "plus": false,
    "cheese": 0,
    "steamid": "76561197960654385",
    "avatar": "...",
    "avatarmedium": "...",
    "avatarfull": "...",
    "profileurl": "...",
    "last_login": null,
    "loccountrycode": "UA"
  }
}
```

## Error Handling

Common HTTP status codes:
- `200` - Success
- `400` - Bad request (invalid parameters)
- `404` - Resource not found
- `429` - Rate limited
- `500` - Internal server error

## Rate Limiting

The self-hosted instance doesn't have rate limiting by default, but you can configure it in the OpenDota core settings if needed.

## Notes

- Replace `{match_id}`, `{account_id}`, `{hero_id}`, etc. with actual IDs
- Not all features may work immediately - some require data collection over time
- Parse requests require Steam credentials configured in `.env`
- Some endpoints may require additional services to be running (check PM2 status)
