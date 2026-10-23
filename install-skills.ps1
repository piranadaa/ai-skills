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
    Copy-Item -Path $Skill.FullName -Destination $Dest -Recurse -Force
    $Count++
}

Write-Host "✅ ติดตั้ง Skills ทั้งหมด $Count รายการ ลงใน Global Skills เรียบร้อยแล้ว!" -ForegroundColor Green
Write-Host "📂 ตำแหน่ง: $GlobalGeminiSkills" -ForegroundColor Cyan
Write-Host "💡 สามารถเรียกใช้งานได้จากทุกโปรเจกต์ในเครื่องนี้ทันที" -ForegroundColor Yellow
