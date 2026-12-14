. "$PSScriptRoot\checks.ps1"

$ids = @(docker ps -q)

if ($LASTEXITCODE -ne 0) {
    throw "Impossible de communiquer avec Docker."
}

if ($ids.Count -eq 0) {
    Write-Warning "Aucun conteneur actif."
    exit 0
}

$results = foreach ($id in $ids) {
    $json = docker container inspect $id | Out-String

    if ($LASTEXITCODE -ne 0) {
        throw "Impossible d'analyser $id"
    }

    $container = @($json | ConvertFrom-Json)[0]

    Get-ContainerAudit -Container $container
}

$results | Format-Table -AutoSize

$folder = Join-Path $PSScriptRoot "reports"

New-Item -ItemType Directory -Path $folder -Force | Out-Null

$date = Get-Date -Format "yyyyMMdd-HHmmss"

$results | Export-Csv "$folder\audit-$date.csv" -NoTypeInformation -Encoding UTF8

ConvertTo-Json -InputObject @($results) -Depth 4 |
    Set-Content "$folder\audit-$date.json" -Encoding UTF8

Write-Host "Rapports enregistres dans reports/" -ForegroundColor Green
