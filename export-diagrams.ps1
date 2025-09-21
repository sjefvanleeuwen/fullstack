# PowerShell script to export PlantUML diagrams to SVG using Kroki service
Write-Host "Exporting PlantUML diagrams using Kroki service..." -ForegroundColor Green

# Create output directory if it doesn't exist
$outputDir = "diagrams\output"
if (!(Test-Path $outputDir)) {
    New-Item -Path $outputDir -ItemType Directory
    Write-Host "Created output directory: $outputDir" -ForegroundColor Yellow
}

# Get all .puml files
$pumlFiles = Get-ChildItem -Path "diagrams\*.puml"

if ($pumlFiles.Count -eq 0) {
    Write-Host "No .puml files found in diagrams directory!" -ForegroundColor Red
    exit 1
}

foreach ($file in $pumlFiles) {
    Write-Host "Processing $($file.Name)..." -ForegroundColor Cyan
    
    try {
        # Read the PlantUML content
        $content = Get-Content $file.FullName -Raw
        
        # Export to SVG using Kroki service
        $outputFile = "diagrams\output\$($file.BaseName).svg"
        Invoke-RestMethod -Uri 'https://kroki.io/plantuml/svg' -Method Post -Body $content -ContentType 'text/plain' -OutFile $outputFile
        
        Write-Host "✓ Created $outputFile" -ForegroundColor Green
    }
    catch {
        Write-Host "✗ Failed to export $($file.Name): $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host "`nDone! All PlantUML diagrams have been exported to SVG format." -ForegroundColor Green
Write-Host "You can now reference them in your markdown files." -ForegroundColor Yellow