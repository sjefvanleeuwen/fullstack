@echo off
echo Exporting PlantUML diagrams using Kroki service...

REM Create output directory if it doesn't exist
if not exist "diagrams\output" mkdir "diagrams\output"

REM Export all .puml files to SVG using Kroki service (more reliable than plantuml.com)
for %%f in (diagrams\*.puml) do (
    echo Processing %%f...
    powershell -Command "$content = Get-Content '%%f' -Raw; Invoke-RestMethod -Uri 'https://kroki.io/plantuml/svg' -Method Post -Body $content -ContentType 'text/plain' -OutFile 'diagrams\output\%%~nf.svg'"
    echo Created diagrams\output\%%~nf.svg
)

echo Done! All PlantUML diagrams have been exported to SVG format.
echo You can now reference them in your markdown files.
pause