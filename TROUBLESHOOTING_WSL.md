# WSL + Docker Desktop Troubleshooting Guide

## Current Issue
Docker Desktop is having trouble with the WSL2 backend. This is a common issue with several solutions.

## Quick Fix Options (Try in Order)

### Option 1: Restart Windows Services
Open PowerShell as Administrator and run:

```powershell
# Restart WSL service
Restart-Service LxssManager

# Wait a moment
Start-Sleep -Seconds 5

# Check WSL status
wsl --list --verbose

# Start Docker Desktop
Start-Process "C:\Program Files\Docker\Docker\Docker Desktop.exe"
```

### Option 2: Reset WSL
```powershell
# Shutdown WSL completely
wsl --shutdown

# Wait 10 seconds
Start-Sleep -Seconds 10

# Start Ubuntu manually
wsl -d Ubuntu

# In another terminal, start Docker Desktop
Start-Process "C:\Program Files\Docker\Docker\Docker Desktop.exe"
```

### Option 3: Update WSL
```powershell
# Update WSL to latest version
wsl --update

# Set WSL2 as default
wsl --set-default-version 2

# Restart computer
Restart-Computer
```

### Option 4: Reinstall Docker Desktop Integration
1. Open Docker Desktop Settings
2. Go to Resources → WSL Integration
3. Uncheck "Ubuntu"
4. Click "Apply & Restart"
5. Wait for Docker to restart
6. Re-check "Ubuntu"
7. Click "Apply & Restart" again

### Option 5: Use Docker without WSL Integration (Temporary Workaround)

If you just want to test OpenDota quickly, you can:

1. **Close Docker Desktop completely**
2. **Open Docker Desktop Settings** (before starting)
3. **Go to General**
4. **Uncheck "Use the WSL 2 based engine"**
5. **Apply & Restart**

This uses Hyper-V instead of WSL2. It works fine for our purposes.

### Option 6: Full Reset (Nuclear Option)

```powershell
# 1. Uninstall Docker Desktop (keep data)
# 2. Run these commands:
wsl --unregister docker-desktop
wsl --unregister docker-desktop-data

# 3. Reinstall Docker Desktop
# Download from: https://www.docker.com/products/docker-desktop/
```

## After Docker is Working

Once Docker Desktop shows "Running" in the system tray:

```powershell
# Verify Docker works
docker ps

# Navigate to project
cd c:\Projects\dota-analyzer

# Start OpenDota
docker-compose up -d

# Check status
docker-compose ps
```

## Alternative: Use Linux VM Instead

If WSL continues to be problematic, you could:
1. Use VirtualBox or VMware with Ubuntu
2. Install Docker in the VM
3. Run OpenDota there

## Quick Test Commands

```powershell
# Check if WSL is working
wsl echo "WSL works"

# Check WSL version
wsl --version

# List distributions
wsl --list --verbose

# Check Docker
docker version
docker ps
```

## Common Error Messages and Fixes

**"context deadline exceeded"**
- WSL is timing out
- Solution: `wsl --shutdown` then restart Docker Desktop

**"file not found"**
- WSL distribution not properly installed
- Solution: Reinstall Ubuntu from Microsoft Store

**"exit status 1"**
- WSL bootstrap failure
- Solution: Update WSL with `wsl --update`

**"The system cannot find the file specified"**
- Docker daemon not running
- Solution: Restart Docker Desktop service

## What I Recommend Right Now

**Easiest solution:** Disable WSL2 integration temporarily
1. Close Docker Desktop
2. Open Settings → General
3. Uncheck "Use the WSL 2 based engine"
4. Restart Docker Desktop
5. Run: `docker-compose up -d`

This will get OpenDota running quickly while you troubleshoot WSL later.

## Need More Help?

If you want me to guide you through any of these steps, just let me know which approach you'd like to try!
