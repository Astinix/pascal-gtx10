# Compile a blanc (fxc, cs_5_1) chaque point d'entree du code HLSL de larp\crates\larp-gpu\src\ambient.rs, comme larp
# le fait au lancement : une erreur de shader se voit ici en secondes au lieu d'un lancement de jeu.
$ErrorActionPreference = 'Stop'
$t = [IO.File]::ReadAllText("$PSScriptRoot\..\larp\crates\larp-gpu\src\ambient.rs")
$src = [regex]::Match($t, 'const SOURCE: &str = r#"\r?\n(.*?)"#;', 'Singleline').Groups[1].Value
$fxc = Get-ChildItem "${env:ProgramFiles(x86)}\Windows Kits\10\bin\*\x64\fxc.exe" | Sort-Object FullName -Descending | Select-Object -First 1 -ExpandProperty FullName
$tmp = Join-Path $env:TEMP 'gtx10-fxc'; New-Item -ItemType Directory -Force $tmp | Out-Null
$ko = 0
foreach ($p in @('KEEP keep', 'PLACE place', 'GATHER gather', 'AIR clear_air', 'REFLECT reflect_light', 'BOUND bound_light', 'RAISE raise')) {
  $def, $entry = $p -split ' '
  $h = Join-Path $tmp "$entry.hlsl"; [IO.File]::WriteAllText($h, "#define $def`n$src")
  $out = & $fxc /nologo /T cs_5_1 /E $entry /Fo (Join-Path $tmp "$entry.cso") $h 2>&1
  if ($LASTEXITCODE) { $ko++; "$entry : ERREUR"; $out | Select-String 'error' | Select-Object -First 5 } else { "$entry : ok" }
}
if ($ko) { exit 1 }
