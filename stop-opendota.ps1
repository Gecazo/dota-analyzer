# Stop OpenDota Services Script for Windows

Write-Host "=" * 60 -ForegroundColor Cyan
Write-Host "  Stopping OpenDota Services" -ForegroundColor Cyan
Write-Host "=" * 60 -ForegroundColor Cyan
Write-Host ""

# Stop all services
Write-Host "Stopping all containers..." -ForegroundColor Yellow
docker-compose down

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "Services stopped successfully!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Note: Data is preserved in Docker volumes." -ForegroundColor Cyan
    Write-Host "To completely remove all data, run: docker-compose down -v" -ForegroundColor Yellow
} else {
    Write-Host ""
    Write-Host "ERROR: Failed to stop services!" -ForegroundColor Red
    Write-Host "You may need to stop containers manually." -ForegroundColor Yellow
}
