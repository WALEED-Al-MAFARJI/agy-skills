$target = Join-Path $env:USERPROFILE ".config\opencode\skills"
if (-not (Test-Path $target)) {
    New-Item -ItemType Directory -Path $target -Force | Out-Null
}

Get-ChildItem -Path $PSScriptRoot -Directory | ForEach-Object {
    Copy-Item -Path $_.FullName -Destination $target -Recurse -Force
}

Write-Host "Installed $((Get-ChildItem -Path $PSScriptRoot -Directory).Count) skills to $target" -ForegroundColor Green
