# Install all skills to Antigravity Global Skills directory on Windows
$ErrorActionPreference = "Stop"

$SourceDir = Join-Path $PSScriptRoot ".agents\skills"
$GlobalGeminiSkills = Join-Path $env:USERPROFILE ".gemini\config\skills"

if (!(Test-Path $GlobalGeminiSkills)) {
    New-Item -ItemType Directory -Path $GlobalGeminiSkills -Force | Out-Null
}

$Skills = Get-ChildItem -Path $SourceDir -Directory
$Count = 0

foreach ($Skill in $Skills) {
    $Dest = Join-Path $GlobalGeminiSkills $Skill.Name
    if (!(Test-Path $Dest)) {
        New-Item -ItemType Directory -Path $Dest -Force | Out-Null
    }
    Copy-Item -Path (Join-Path $Skill.FullName "*") -Destination $Dest -Recurse -Force
    $Count++
}

Write-Host "Success: Installed all $Count skills to Global Skills directory!" -ForegroundColor Green
Write-Host "Location: $GlobalGeminiSkills" -ForegroundColor Cyan
Write-Host "All projects on this machine can now use these skills." -ForegroundColor Yellow