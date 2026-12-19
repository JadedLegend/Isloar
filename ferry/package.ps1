# Run from the project root: ./ferry/package.ps1
# Stage only the study, so the existing arena remains the default project.
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath (Split-Path $PSScriptRoot -Parent)
$godot = "$env:LOCALAPPDATA/Programs/Godot/4.4.1/Godot_v4.4.1-stable_win64_console.exe"
$out = (New-Item -ItemType Directory -Force build).FullName
$stage = (New-Item -ItemType Directory -Path (Join-Path $env:TEMP ('LastFerry-' + [guid]::NewGuid()))).FullName
New-Item -ItemType Directory "$stage/ferry" | Out-Null
Copy-Item icon.svg $stage
Copy-Item ferry/*.tscn,ferry/*.gd,ferry/*.gdshader "$stage/ferry"
(Get-Content project.godot -Raw).Replace('res://training.tscn','res://ferry/present.tscn').Replace('"Crucible"','"Last Ferry"') | Set-Content "$stage/project.godot" -Encoding ascii
(Get-Content export_presets.cfg -Raw).Replace('org.isloar.crucible','org.isloar.lastferry').Replace('Crucible','LastFerry') | Set-Content "$stage/export_presets.cfg" -Encoding ascii
function Invoke-GodotStep($name, $params) {
    $log = "$out/ferry-$name.log"
    & $godot --headless --path $stage @params *> $log
    if ($LASTEXITCODE -ne 0 -or (Select-String -Path $log -Pattern 'ERROR:')) {throw "Check $log"}
    Write-Host "$name OK"
}
Invoke-GodotStep 'import' @('--import')
Invoke-GodotStep 'windows' @('--export-debug','Windows Desktop',"$out/LastFerry.exe")
Invoke-GodotStep 'android' @('--export-debug','Android',"$out/LastFerry.apk")
