# Docker Desktop Fix - Disable WSL Integration
# This script helps switch Docker Desktop to Windows containers mode
# to avoid WSL configuration issues

Write-Host ""
Write-Host "=" * 70 -ForegroundColor Yellow
Write-Host "  Docker Desktop WSL Issue Detected" -ForegroundColor Yellow
Write-Host "=" * 70 -ForegroundColor Yellow
Write-Host ""
Write-Host "The error 'failed to write file: exit status 0xffffffff' indicates" -ForegroundColor White
Write-Host "a permissions problem with Docker configuring WSL Ubuntu." -ForegroundColor White
Write-Host ""

Write-Host "RECOMMENDED FIX:" -ForegroundColor Cyan
Write-Host ""
Write-Host "Option 1: Manual Fix (Easiest)" -ForegroundColor Green
Write-Host "  1. Right-click Docker Desktop icon in system tray" -ForegroundColor White
Write-Host "  2. Click 'Quit Docker Desktop'" -ForegroundColor White
Write-Host "  3. Wait 5 seconds" -ForegroundColor White
Write-Host "  4. Open Docker Desktop again" -ForegroundColor White
Write-Host "  5. Click Settings (gear icon)" -ForegroundColor White
Write-Host "  6. Go to 'Resources' → 'WSL Integration'" -ForegroundColor White
Write-Host "  7. Turn OFF 'Enable integration with my default WSL distro'" -ForegroundColor White
Write-Host "  8. Turn OFF integration for 'Ubuntu'" -ForegroundColor White
Write-Host "  9. Click 'Apply & Restart'" -ForegroundColor White
Write-Host "" 
Write-Host "This will run Docker in Windows mode, which works fine for OpenDota!" -ForegroundColor Gray
Write-Host ""

Write-Host "Option 2: Fix WSL Permissions (Advanced)" -ForegroundColor Green
Write-Host "  Run these commands in PowerShell (as Administrator):" -ForegroundColor White
Write-Host ""
Write-Host "  wsl --shutdown" -ForegroundColor Yellow
Write-Host "  wsl -d Ubuntu -u root chmod 777 /home" -ForegroundColor Yellow
Write-Host "  wsl -d Ubuntu -u root mkdir -p /home/`$USER/.docker" -ForegroundColor Yellow
Write-Host "  wsl -d Ubuntu -u root chown -R `$USER:`$USER /home/`$USER/.docker" -ForegroundColor Yellow
Write-Host ""
Write-Host "Then restart Docker Desktop" -ForegroundColor White
Write-Host ""

Write-Host "Option 3: Quick Test (Try This Now)" -ForegroundColor Green
Write-Host "  Let me try to fix permissions automatically..." -ForegroundColor White
Write-Host ""

$continue = Read-Host "Try automatic fix? (y/n)"

if ($continue -eq "y" -or $continue -eq "Y") {
    Write-Host ""
    Write-Host "Attempting automatic fix..." -ForegroundColor Yellow
    
    # Stop Docker
    Write-Host "  1. Stopping Docker Desktop..." -ForegroundColor Gray
    Get-Process | Where-Object {$_.ProcessName -like "*docker*"} | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 3
    
    # Shutdown WSL
    Write-Host "  2. Shutting down WSL..." -ForegroundColor Gray
    wsl --shutdown
    Start-Sleep -Seconds 3
    
    # Fix permissions in WSL
    Write-Host "  3. Fixing WSL permissions..." -ForegroundColor Gray
    wsl -d Ubuntu -u root bash -c "mkdir -p /root/.docker && chmod 755 /root/.docker"
    
    # Get current Windows user
    $winUser = $env:USERNAME
    wsl -d Ubuntu -u root bash -c "mkdir -p /home/$winUser/.docker && chmod 755 /home/$winUser/.docker && chown -R $winUser /home/$winUser 2>/dev/null || true"
    
    # Restart Docker
    Write-Host "  4. Starting Docker Desktop..." -ForegroundColor Gray
    Start-Process "C:\Program Files\Docker\Docker\Docker Desktop.exe"
    
    Write-Host ""
    Write-Host "✓ Fix applied!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Waiting 30 seconds for Docker to start..." -ForegroundColor Yellow
    Start-Sleep -Seconds 30
    
    # Test Docker
    Write-Host "Testing Docker..." -ForegroundColor Cyan
    docker ps 2>&1 | Out-Null
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Docker is working!" -ForegroundColor Green
        Write-Host ""
        Write-Host "You can now run: docker-compose up -d" -ForegroundColor Yellow
    } else {
        Write-Host "✗ Still having issues" -ForegroundColor Red
        Write-Host "Please try Option 1 (Manual Fix) above" -ForegroundColor Yellow
    }
} else {
    Write-Host ""
    Write-Host "Please follow Option 1 above manually." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "After fixing, run: docker-compose up -d" -ForegroundColor Cyan
}

Write-Host ""
