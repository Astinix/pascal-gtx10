param([string]$Larp = 'C:\Larp', [switch]$ArretSeul)
# Ferme le jeu proprement (larp.exe et ses fenetres cmd / powershell parentes) puis relance Jouer-GTX10.cmd.
# larp ne quitte pas sur fermeture de fenetre : sans ca il reste en memoire 45 a 60 s.
# Apres ~2 min : ecran "Selecteur de profil" -> .\touches.ps1 -Seq 'd:0D,w:300,u:0D' (Entree).
foreach ($lp in Get-Process larp -ErrorAction SilentlyContinue) {
  $chain = @(); $p = Get-CimInstance Win32_Process -Filter "ProcessId=$($lp.Id)"
  while ($p) { $chain += $p; $p = Get-CimInstance Win32_Process -Filter "ProcessId=$($p.ParentProcessId)" }
  [array]::Reverse($chain)
  foreach ($c in $chain) { if ($c.Name -in 'cmd.exe', 'powershell.exe', 'larp.exe') { "arret $($c.ProcessId) $($c.Name)"; Stop-Process -Id $c.ProcessId -Force -ErrorAction SilentlyContinue } }
}
$t = 0; while ((Get-Process larp -ErrorAction SilentlyContinue) -and $t -lt 60) { Start-Sleep 1; $t++ }
if (Get-Process larp -ErrorAction SilentlyContinue) { 'larp toujours present'; exit 1 }
if ($ArretSeul) { return }
Start-Process -FilePath 'cmd.exe' -ArgumentList '/c', "`"$Larp\Jouer-GTX10.cmd`"" -WorkingDirectory $Larp
'relance'
