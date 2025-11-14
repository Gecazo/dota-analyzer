# Test OpenDota Setup - Automated
# This script waits for Docker and then starts all services

Write-Host ""
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  OpenDota Testing Script" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

# Function to check if Docker is ready
function Test-DockerReady {
    try {
        $result = docker info 2>&1
        return $LASTEXITCODE -eq 0
    } catch {
        return $false
    }
}

# Wait for Docker to be ready
Write-Host "Checking Docker status..." -ForegroundColor Yellow
$maxAttempts = 30
$attempt = 0

while (-not (Test-DockerReady) -and $attempt -lt $maxAttempts) {
    $attempt++
    Write-Host "  Waiting for Docker Desktop... ($attempt/$maxAttempts)" -ForegroundColor Gray
    Start-Sleep -Seconds 2
}

if (-not (Test-DockerReady)) {
    Write-Host ""
    Write-Host "ERROR: Docker Desktop is not running!" -ForegroundColor Red
    Write-Host "Please start Docker Desktop manually and run this script again." -ForegroundColor Yellow
    exit 1
}

Write-Host "  Docker is ready!" -ForegroundColor Green
Write-Host ""

# Start services
Write-Host "Starting OpenDota services..." -ForegroundColor Yellow
docker-compose up -d

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "ERROR: Failed to start services!" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "Services starting... waiting for containers to initialize" -ForegroundColor Yellow
Start-Sleep -Seconds 5

# Show container status
Write-Host ""
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  Container Status" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
docker-compose ps

Write-Host ""
Write-Host "=====================================" -ForegroundColor Green
Write-Host "  Next Steps" -ForegroundColor Green
Write-Host "=====================================" -ForegroundColor Green
Write-Host ""
Write-Host "1. Wait 2-3 minutes for all services to become healthy" -ForegroundColor White
Write-Host "   (especially Cassandra takes time to initialize)" -ForegroundColor Gray
Write-Host ""
Write-Host "2. Initialize the database:" -ForegroundColor White
Write-Host "   docker exec -it odota-core bash" -ForegroundColor Yellow
Write-Host "   npm install" -ForegroundColor Yellow
Write-Host "   psql `$POSTGRES_URL -f sql/create_tables.sql" -ForegroundColor Yellow
Write-Host "   pm2 start ecosystem.config.js --only web" -ForegroundColor Yellow
Write-Host ""
Write-Host "3. Test the API:" -ForegroundColor White
Write-Host "   curl http://localhost:5000/api/health" -ForegroundColor Yellow
Write-Host ""
Write-Host "View logs: docker-compose logs -f" -ForegroundColor Gray
Write-Host "Stop services: docker-compose down" -ForegroundColor Gray
Write-Host ""
