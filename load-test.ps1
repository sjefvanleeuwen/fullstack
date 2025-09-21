# Quick Load Test - 1000 requests for monitoring validation

Write-Host "🚀 Starting load test - 1000 requests..." -ForegroundColor Green

$totalRequests = 1000
$startTime = Get-Date
$successCount = 0
$errorCount = 0

Write-Host "Target: $totalRequests requests as fast as possible" -ForegroundColor Yellow
Write-Host "GraphQL endpoint: http://localhost:5000/graphql" -ForegroundColor Gray
Write-Host ""

for ($i = 1; $i -le $totalRequests; $i++) {
    try {
        # Send GraphQL request
        Invoke-RestMethod -Uri "http://localhost:5000/graphql" -Method POST -Body '{"query":"{ __schema { types { name } } }"}' -ContentType "application/json" | Out-Null
        $successCount++
        
        # Show progress every 100 requests
        if ($i % 100 -eq 0) {
            $elapsed = (Get-Date) - $startTime
            $rate = $i / $elapsed.TotalSeconds
            Write-Host "Progress: $i/$totalRequests | Rate: $([math]::Round($rate, 1)) req/s | Elapsed: $([math]::Round($elapsed.TotalSeconds, 1))s" -ForegroundColor Cyan
        }
    }
    catch {
        $errorCount++
        if ($errorCount -le 5) {
            Write-Host "Error on request $i : $($_.Exception.Message)" -ForegroundColor Red
        }
    }
}

$endTime = Get-Date
$totalDuration = ($endTime - $startTime).TotalSeconds
$actualRate = $successCount / $totalDuration

Write-Host ""
Write-Host "📊 Load test completed!" -ForegroundColor Green
Write-Host "===================="
Write-Host "✅ Successful requests: $successCount" -ForegroundColor Green
Write-Host "❌ Failed requests: $errorCount" -ForegroundColor Red
Write-Host "⏱️  Total duration: $([math]::Round($totalDuration, 2)) seconds" -ForegroundColor White
Write-Host "🎯 Average rate: $([math]::Round($actualRate, 2)) requests/second" -ForegroundColor White
Write-Host ""
Write-Host "🔍 Check your monitoring dashboards now:" -ForegroundColor Cyan
Write-Host "   • Grafana: http://localhost:3000/dashboards" -ForegroundColor White
Write-Host "   • Prometheus: http://localhost:9090" -ForegroundColor White
Write-Host "   • Jaeger: http://localhost:16686" -ForegroundColor White