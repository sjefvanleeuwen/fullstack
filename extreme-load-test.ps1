# EXTREME Load Test - 100,000 requests for stress testing

Write-Host " EXTREME LOAD TEST - 100,000 requests!" -ForegroundColor Red
Write-Host "This will stress test the entire observability stack..." -ForegroundColor Yellow

$totalRequests = 100000
$startTime = Get-Date
$successCount = 0
$errorCount = 0
$batchSize = 1000

Write-Host ""
Write-Host "Target: $totalRequests requests" -ForegroundColor Red
Write-Host "Batch size: $batchSize requests per progress update" -ForegroundColor Yellow
Write-Host "GraphQL endpoint: http://localhost:5000/graphql" -ForegroundColor Gray
Write-Host ""
Write-Host " Starting extreme load test..." -ForegroundColor Green
Write-Host ""

for ($i = 1; $i -le $totalRequests; $i++) {
    try {
        # Send GraphQL request
        Invoke-RestMethod -Uri "http://localhost:5000/graphql" -Method POST -Body '{"query":"{ __schema { types { name } } }"}' -ContentType "application/json" | Out-Null
        $successCount++
        
        # Show progress every 1000 requests
        if ($i % $batchSize -eq 0) {
            $elapsed = (Get-Date) - $startTime
            $rate = $i / $elapsed.TotalSeconds
            $percentage = ($i / $totalRequests) * 100
            $eta = ($totalRequests - $i) / $rate
            
            Write-Host "Progress: $i/$totalRequests ($([math]::Round($percentage, 1))%) | Rate: $([math]::Round($rate, 1)) req/s | ETA: $([math]::Round($eta, 0))s | Errors: $errorCount" -ForegroundColor Cyan
        }
    }
    catch {
        $errorCount++
        if ($errorCount -le 10) {
            Write-Host "Error on request $i : $($_.Exception.Message)" -ForegroundColor Red
        }
        elseif ($errorCount -eq 11) {
            Write-Host "More errors occurring... (suppressing further error messages)" -ForegroundColor Red
        }
    }
}

$endTime = Get-Date
$totalDuration = ($endTime - $startTime).TotalSeconds
$actualRate = $successCount / $totalDuration

Write-Host ""
Write-Host "EXTREME LOAD TEST COMPLETED!" -ForegroundColor Red
Write-Host "=================================" -ForegroundColor Red
Write-Host "Successful requests: $successCount" -ForegroundColor Green
Write-Host "Failed requests: $errorCount" -ForegroundColor Red
Write-Host "Success rate: $([math]::Round(($successCount / $totalRequests) * 100, 2))%" -ForegroundColor White
Write-Host "Total duration: $([math]::Round($totalDuration, 2)) seconds" -ForegroundColor White
Write-Host "Average rate: $([math]::Round($actualRate, 2)) requests/second" -ForegroundColor White
Write-Host "Total data points: $successCount metrics entries" -ForegroundColor White
Write-Host ""
Write-Host "Your monitoring systems should be LOADED with data:" -ForegroundColor Yellow
Write-Host "    Grafana: http://localhost:3000/dashboards" -ForegroundColor White
Write-Host "    Prometheus: http://localhost:9090" -ForegroundColor White
Write-Host "    Jaeger: http://localhost:16686" -ForegroundColor White
Write-Host ""
Write-Host "Observability Stack Performance Test Complete!" -ForegroundColor Green
