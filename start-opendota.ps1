# OpenDota Startup Script for Windows
# This script helps you start and manage your OpenDota instance

Write-Host "=" * 60 -ForegroundColor Cyan
Write-Host "  OpenDota Self-Hosted Instance Manager" -ForegroundColor Cyan
Write-Host "=" * 60 -ForegroundColor Cyan
Write-Host ""

# Check if Docker is running
$dockerRunning = docker info 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Docker is not running!" -ForegroundColor Red
    Write-Host "Please start Docker Desktop and try again." -ForegroundColor Yellow
    exit 1
}

# Check if .env file exists and is configured
$envFile = "opendota-core\.env"
if (-not (Test-Path $envFile)) {
    Write-Host "ERROR: .env file not found!" -ForegroundColor Red
    Write-Host "Please create $envFile with your Steam API credentials." -ForegroundColor Yellow
    exit 1
}

# Check if Steam API key is configured
$envContent = Get-Content $envFile -Raw
if ($envContent -match "YOUR_STEAM_API_KEY_HERE") {
    Write-Host "WARNING: Steam API key not configured!" -ForegroundColor Yellow
    Write-Host "Edit $envFile and add your Steam API key." -ForegroundColor Yellow
    Write-Host ""
    $continue = Read-Host "Continue anyway? (y/n)"
    if ($continue -ne "y") {
        exit 1
    }
}

Write-Host "Starting OpenDota services..." -ForegroundColor Green
Write-Host ""

# Start docker-compose
docker-compose up -d

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "=" * 60 -ForegroundColor Green
    Write-Host "  Services Started Successfully!" -ForegroundColor Green
    Write-Host "=" * 60 -ForegroundColor Green
    Write-Host ""
    Write-Host "Waiting for services to initialize (this may take 2-3 minutes)..." -ForegroundColor Yellow
    Write-Host ""
    
    # Wait a bit for services to start
    Start-Sleep -Seconds 10
    
    # Show container status
    Write-Host "Container Status:" -ForegroundColor Cyan
    docker-compose ps
    
    Write-Host ""
    Write-Host "Next Steps:" -ForegroundColor Cyan
    Write-Host "1. Wait for all services to be healthy (especially Cassandra)" -ForegroundColor White
    Write-Host "2. Initialize the database:" -ForegroundColor White
    Write-Host "   docker exec -it odota-core bash" -ForegroundColor Yellow
    Write-Host "   npm install" -ForegroundColor Yellow
    Write-Host "   psql `$POSTGRES_URL -f sql/create_tables.sql" -ForegroundColor Yellow
    Write-Host "   pm2 start ecosystem.config.js --only web" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "3. Access the API at: http://localhost:5000/api" -ForegroundColor White
    Write-Host ""
    Write-Host "Useful Commands:" -ForegroundColor Cyan
    Write-Host "  View logs:           docker-compose logs -f" -ForegroundColor White
    Write-Host "  Stop services:       docker-compose down" -ForegroundColor White
    Write-Host "  Restart services:    docker-compose restart" -ForegroundColor White
    Write-Host "  View container list: docker-compose ps" -ForegroundColor White
    Write-Host ""
    
} else {
    Write-Host ""
    Write-Host "ERROR: Failed to start services!" -ForegroundColor Red
    Write-Host "Check the logs with: docker-compose logs" -ForegroundColor Yellow
    exit 1
}
