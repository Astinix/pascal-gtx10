param(
  [string[]]$Configs = @(''),
  [int]$Attente = 4,
  [string]$Sortie = 'banc',
  [hashtable]$Zones = @{ bas = @(100, 880, 1700, 190); gauche = @(0, 420, 420, 400); droite = @(1100, 420, 800, 400) },
  [string]$Larp = 'C:\Larp'
)
# Banc A/B en direct : pour chaque config (cle=valeur;cle=valeur ajoutes aux reglages de reference), l'ecrit dans
# ambient-live.txt (larp le relit en ~0,5 s), attend $Attente s, capture l'ecran (1920x1080) et mesure chaque zone
# (x, y, largeur, hauteur) : luminance moyenne et % de pixels > 200. Remet le fichier de reference a la fin.
# Reference : $Larp\ambient-live.txt tel qu'il est au lancement du banc.
# Regles : vue immobile (personnage assis, vise avec clic droit, ou jumelles), repeter la config de reference
# en premier ET en dernier (derive de l'accumulation du jeu), ne comparer que des captures de la meme vue.
# Exemple : .\banc.ps1 -Configs '','night=0.1','night=0','' -Zones @{ mur = @(600,100,180,600) }
Add-Type -AssemblyName System.Drawing
if (-not ('BancDpi.U' -as [type])) { Add-Type -Namespace BancDpi -Name U -MemberDefinition '[DllImport("user32.dll")] public static extern bool SetProcessDPIAware();' }
[BancDpi.U]::SetProcessDPIAware() | Out-Null
$live = Join-Path $Larp 'ambient-live.txt'
$ref = [IO.File]::ReadAllText($live)
$dir = Join-Path $PSScriptRoot '..\captures'; New-Item -ItemType Directory -Force $dir | Out-Null
$n = 0
try {
  foreach ($c in $Configs) {
    $lines = @($ref -split "`r?`n" | Where-Object { $_ })
    foreach ($kv in ($c -split ';' | Where-Object { $_ })) { $k = ($kv -split '=')[0].Trim(); $lines = @($lines | Where-Object { $_ -notmatch "^\s*$k\s*=" }) + $kv }
    [IO.File]::WriteAllText($live, (($lines -join "`n") + "`n"))
    Start-Sleep $Attente
    $b = New-Object Drawing.Bitmap 1920, 1080; $g = [Drawing.Graphics]::FromImage($b); $g.CopyFromScreen(0, 0, 0, 0, $b.Size); $g.Dispose()
    $n++; $b.Save((Join-Path $dir "$Sortie-$n.png"), [Drawing.Imaging.ImageFormat]::Png)
    $r = foreach ($z in $Zones.GetEnumerator()) { $a = $z.Value; $sum = 0; $w = 0; $cnt = 0
      for ($y = $a[1]; $y -lt $a[1] + $a[3]; $y += 3) { for ($x = $a[0]; $x -lt $a[0] + $a[2]; $x += 3) { $p = $b.GetPixel($x, $y); $l = 0.2126 * $p.R + 0.7152 * $p.G + 0.0722 * $p.B; $sum += $l; $cnt++; if ($l -gt 200) { $w++ } } }
      '{0} {1,5:N1} ({2,4:N1}%)' -f $z.Key, ($sum / $cnt), (100 * $w / $cnt) }
    $b.Dispose()
    '{0,-2} {1,-40} {2}' -f $n, $(if ($c) { $c } else { '(reference)' }), ($r -join '  ')
  }
} finally { [IO.File]::WriteAllText($live, $ref) }
