# CMS Gateway - Complete Cleanup Script

Write-Host "Cleaning up CMS Gateway observability stack..." -ForegroundColor Yellow

# Stop and remove all containers and volumes
Write-Host "Stopping containers and removing volumes..." -ForegroundColor Gray
docker-compose -f docker-compose.full.yml down -v

# Remove CMS Gateway image to force fresh build
Write-Host "Removing CMS Gateway Docker image..." -ForegroundColor Gray
docker rmi cms-cms-gateway:latest -f 2>$null

# Clean up any orphaned containers or networks
Write-Host "Cleaning up orphaned resources..." -ForegroundColor Gray
docker system prune -f

Write-Host ""
Write-Host "✅ Complete cleanup finished!" -ForegroundColor Green
Write-Host "Ready for fresh virgin setup with .\start.ps1" -ForegroundColor Cyan