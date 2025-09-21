# Grafana Data Sources Configuration Script

Write-Host "Configuring Grafana data sources..." -ForegroundColor Yellow

# Wait for Grafana to be fully ready
Write-Host "Waiting for Grafana to be ready..." -ForegroundColor Gray
do {
    try {
        $response = Invoke-RestMethod -Uri "http://localhost:3000/api/health" -Method GET -ErrorAction SilentlyContinue
        if ($response.database -eq "ok") {
            Write-Host "Grafana is ready!" -ForegroundColor Green
            break
        }
    }
    catch {
        Write-Host "Grafana not ready yet, waiting..." -ForegroundColor Gray
    }
    Start-Sleep -Seconds 2
} while ($true)

# Create authentication header (admin:admin)
$auth = [System.Convert]::ToBase64String([System.Text.Encoding]::ASCII.GetBytes("admin:admin"))
$headers = @{
    "Authorization" = "Basic $auth"
    "Content-Type" = "application/json"
}

# Configure Prometheus data source
Write-Host "Adding Prometheus data source..." -ForegroundColor Cyan
$prometheusConfig = @{
    name = "Prometheus"
    type = "prometheus"
    url = "http://prometheus:9090"
    access = "proxy"
    isDefault = $true
    basicAuth = $false
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri "http://localhost:3000/api/datasources" -Method POST -Headers $headers -Body $prometheusConfig
    Write-Host "Prometheus data source added successfully" -ForegroundColor Green
}
catch {
    if ($_.Exception.Response.StatusCode -eq 409) {
        Write-Host "Prometheus data source already exists" -ForegroundColor Yellow
    }
    else {
        Write-Host "Failed to add Prometheus data source: $($_.Exception.Message)" -ForegroundColor Red
    }
}

# Configure Jaeger data source
Write-Host "Adding Jaeger data source..." -ForegroundColor Cyan
$jaegerConfig = @{
    name = "Jaeger"
    type = "jaeger"
    url = "http://jaeger:16686"
    access = "proxy"
    basicAuth = $false
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri "http://localhost:3000/api/datasources" -Method POST -Headers $headers -Body $jaegerConfig
    Write-Host "Jaeger data source added successfully" -ForegroundColor Green
}
catch {
    if ($_.Exception.Response.StatusCode -eq 409) {
        Write-Host "Jaeger data source already exists" -ForegroundColor Yellow
    }
    else {
        Write-Host "Failed to add Jaeger data source: $($_.Exception.Message)" -ForegroundColor Red
    }
}

# Verify data sources
Write-Host ""
Write-Host "Verifying data sources..." -ForegroundColor Cyan
try {
    $datasources = Invoke-RestMethod -Uri "http://localhost:3000/api/datasources" -Method GET -Headers $headers
    Write-Host "Configured data sources:" -ForegroundColor Green
    foreach ($ds in $datasources) {
        Write-Host "  - $($ds.name) ($($ds.type)) at $($ds.url)" -ForegroundColor White
    }
}
catch {
    Write-Host "Failed to verify data sources: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""
Write-Host "Grafana configuration complete!" -ForegroundColor Green
Write-Host "Access Grafana at: http://localhost:3000 (admin/admin)" -ForegroundColor Cyan
Write-Host "Access Jaeger at: http://localhost:16686" -ForegroundColor Cyan
Write-Host "Access Prometheus at: http://localhost:9090" -ForegroundColor Cyan