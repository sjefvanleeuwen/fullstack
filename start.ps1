# CMS Gateway with Observability - One-Command Setup Script

Write-Host "Starting CMS Gateway with full observability stack..." -ForegroundColor Green

# Navigate to CMS directory
Set-Location "c:\source\cms"

# Clean up any existing containers and volumes for virgin start
Write-Host "Ensuring clean slate - removing existing containers and volumes..." -ForegroundColor Yellow
docker-compose -f docker-compose.full.yml down -v 2>$null

Write-Host "Starting observability stack (Jaeger, Prometheus, Grafana, OTEL Collector)..." -ForegroundColor Yellow
docker-compose -f docker-compose.full.yml up -d

Write-Host "Waiting for services to start..." -ForegroundColor Yellow
Start-Sleep -Seconds 15

# Configure Grafana data sources (always run for virgin setup)
Write-Host "Configuring Grafana data sources..." -ForegroundColor Cyan
& ".\configure-grafana.ps1"

# Create HTTP dashboard (always run for virgin setup)
Write-Host "Creating HTTP monitoring dashboard..." -ForegroundColor Cyan
& ".\create-http-dashboard.ps1"

Write-Host ""
Write-Host "🚀 Fresh observability stack is ready!" -ForegroundColor Green
Write-Host "✅ All components configured from scratch" -ForegroundColor Green
Write-Host ""
Write-Host "Access your services:" -ForegroundColor Cyan
Write-Host "   • CMS Gateway: http://localhost:5000/graphql" -ForegroundColor White
Write-Host "   • Grafana:     http://localhost:3000 (admin/admin)" -ForegroundColor White
Write-Host "   • Jaeger:      http://localhost:16686" -ForegroundColor White  
Write-Host "   • Prometheus:  http://localhost:9090" -ForegroundColor White
Write-Host "   • Metrics:     http://localhost:5000/metrics" -ForegroundColor White
Write-Host ""
Write-Host "📊 Your HTTP monitoring dashboard is ready at:" -ForegroundColor Cyan
Write-Host "   http://localhost:3000/dashboards" -ForegroundColor White
Write-Host ""
Write-Host "To stop everything:" -ForegroundColor Red
Write-Host "   docker-compose -f docker-compose.full.yml down -v" -ForegroundColor White
