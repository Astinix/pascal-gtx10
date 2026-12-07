param([string[]]$Chemins = @("$PSScriptRoot\.."), [switch]$Binaires)
# Cherche des infos personnelles avant publication : chemins de profil (C:\Users\<nom>, /home/<nom>), adresses mail,
# et les motifs de outils\motifs-perso.txt (un par ligne, regex ; fichier ignore par git : ton pseudo, ton nom...).
# Faux positifs connus (code amont) : outils\scan-ignorer.txt (motifs -like, un par ligne).
# Textes et binaires (chaines ASCII et UTF-16). Code de sortie 1 si quelque chose est trouve.
$generic = @('[A-Za-z]:\\Users\\(?!Public\\|Default\\|runneradmin\\)[^\\\s"'']{2,}', '/home/[a-z_][a-z0-9_-]{1,}', '[A-Za-z0-9._%+-]+@(?!users\.noreply\.github\.com|anthropic\.com|example\.(com|org))[A-Za-z0-9-]+\.[A-Za-z.]{2,}')
$local = Join-Path $PSScriptRoot 'motifs-perso.txt'
$allowFile = Join-Path $PSScriptRoot 'scan-ignorer.txt'
$allow = if (Test-Path $allowFile) { @(Get-Content $allowFile | Where-Object { $_ -and $_ -notmatch '^\s*#' }) } else { @() }
$mine = if (Test-Path $local) { @(Get-Content $local | Where-Object { $_ -and $_ -notmatch '^\s*#' }) } else { @() }
if (-not $mine.Count) { Write-Warning "outils\motifs-perso.txt absent ou vide : seuls les motifs generiques sont cherches." }
$re = [regex]::new('(' + (($generic + $mine) -join '|') + ')', 'IgnoreCase')
$skipDirs = '\\(\.git|target[^\\]*|node_modules)\\'
$found = 0
foreach ($root in $Chemins) {
  $files = if (Test-Path $root -PathType Leaf) { Get-Item $root } else { Get-ChildItem $root -Recurse -File -Force | Where-Object { $_.FullName -notmatch $skipDirs } }
  foreach ($f in $files) {
    if ($f.Name -in 'motifs-perso.txt', 'scan-ignorer.txt' -or $f.Extension -eq '.zip') { continue }  # zip : scanner son contenu avant compression (paquet.ps1)
    $bytes = [IO.File]::ReadAllBytes($f.FullName)
    $texts = @([Text.Encoding]::ASCII.GetString($bytes))
    if ($Binaires -or $f.Extension -in '.exe', '.dll', '.pdb', '.bin') { $texts += [Text.Encoding]::Unicode.GetString($bytes) }
    $hits = foreach ($t in $texts) { foreach ($m in $re.Matches($t)) { $m.Value } }
    $hits = @($hits | Where-Object { $h = $_; $h -notmatch 'noreply|anthropic' -and -not ($allow | Where-Object { $h -like $_ }) } | Sort-Object -Unique)
    if ($hits.Count) { $found += $hits.Count; '{0} : {1}' -f $f.FullName, (($hits | Select-Object -First 5) -join ' | ') }
  }
}
if ($found) { "$found trouvaille(s) : a corriger avant de publier."; exit 1 } else { 'Rien de personnel trouve.'; exit 0 }
