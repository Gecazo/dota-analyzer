# Wait for Docker and Start OpenDota
# This script monitors Docker status and starts services when ready

Write-Host ""
Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host "  Waiting for Docker Desktop to be ready..." -ForegroundColor Cyan
Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host ""

$maxAttempts = 60
$attempt = 0
$dockerReady = $false

while (-not $dockerReady -and $attempt -lt $maxAttempts) {
    $attempt++
    
    try {
        $result = docker ps 2>&1
        if ($LASTEXITCODE -eq 0) {
            $dockerReady = $true
            Write-Host "`n✓ Docker is ready!" -ForegroundColor Green
        } else {
            Write-Host "." -NoNewline -ForegroundColor Gray
            Start-Sleep -Seconds 2
        }
    } catch {
        Write-Host "." -NoNewline -ForegroundColor Gray
        Start-Sleep -Seconds 2
    }
    
    # Show status every 10 attempts
    if ($attempt % 15 -eq 0) {
        Write-Host "`n  Still waiting... ($attempt seconds elapsed)" -ForegroundColor Yellow
    }
}

if (-not $dockerReady) {
    Write-Host "`n`n✗ Docker Desktop did not start in time" -ForegroundColor Red
    Write-Host "Please check:" -ForegroundColor Yellow
    Write-Host "  1. Docker Desktop is running (check system tray)" -ForegroundColor White
    Write-Host "  2. No error messages in Docker Desktop" -ForegroundColor White
    Write-Host "  3. WSL is working: wsl --list --verbose" -ForegroundColor White
    Write-Host "`nSee TROUBLESHOOTING_WSL.md for more help" -ForegroundColor Gray
    exit 1
}

Write-Host ""
Write-Host "=" * 70 -ForegroundColor Green
Write-Host "  Starting OpenDota Services" -ForegroundColor Green
Write-Host "=" * 70 -ForegroundColor Green
Write-Host ""

docker-compose up -d

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Start-Sleep -Seconds 3
    
    Write-Host "=" * 70 -ForegroundColor Cyan
    Write-Host "  Container Status" -ForegroundColor Cyan
    Write-Host "=" * 70 -ForegroundColor Cyan
    docker-compose ps
    
    Write-Host ""
    Write-Host "=" * 70 -ForegroundColor Green
    Write-Host "  OpenDota is Starting!" -ForegroundColor Green
    Write-Host "=" * 70 -ForegroundColor Green
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor White
    Write-Host "  1. Wait 2-3 minutes for all services to become healthy" -ForegroundColor Gray
    Write-Host "  2. Initialize database:" -ForegroundColor Gray
    Write-Host "     docker exec -it odota-core bash" -ForegroundColor Yellow
    Write-Host "     npm install" -ForegroundColor Yellow
    Write-Host "     psql `$POSTGRES_URL -f sql/create_tables.sql" -ForegroundColor Yellow
    Write-Host "     pm2 start ecosystem.config.js --only web" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "  3. Test API:" -ForegroundColor Gray
    Write-Host "     curl http://localhost:5000/api/health" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Useful commands:" -ForegroundColor White
    Write-Host "  docker-compose logs -f     # View logs" -ForegroundColor Gray
    Write-Host "  docker-compose ps          # Check status" -ForegroundColor Gray
    Write-Host "  docker-compose down        # Stop services" -ForegroundColor Gray
    Write-Host ""
} else {
    Write-Host ""
    Write-Host "✗ Failed to start services!" -ForegroundColor Red
    Write-Host "Run 'docker-compose logs' to see errors" -ForegroundColor Yellow
    exit 1
}
