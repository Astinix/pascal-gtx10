param([string]$Name = 'crop', [int]$X = 0, [int]$Y = 0, [int]$W = 640, [int]$H = 360, [int]$Scale = 1)
# Capture d'une zone de l'ecran principal en pixels natifs, agrandie x$Scale, dans captures\.
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
if (-not ('CR1.U' -as [type])) { Add-Type -Namespace CR1 -Name U -MemberDefinition '[DllImport("user32.dll")] public static extern bool SetProcessDPIAware();' }
[CR1.U]::SetProcessDPIAware() | Out-Null
$b = New-Object System.Drawing.Bitmap $W, $H
$g = [System.Drawing.Graphics]::FromImage($b); $g.CopyFromScreen($X, $Y, 0, 0, (New-Object System.Drawing.Size $W, $H)); $g.Dispose()
$d = Join-Path $PSScriptRoot '..\captures'; New-Item -ItemType Directory -Force $d | Out-Null; $out = Join-Path $d "$Name.png"
if ($Scale -gt 1) { $z = New-Object System.Drawing.Bitmap ($W * $Scale), ($H * $Scale); $g = [System.Drawing.Graphics]::FromImage($z); $g.InterpolationMode = 'NearestNeighbor'; $g.PixelOffsetMode = 'Half'; $g.DrawImage($b, 0, 0, $W * $Scale, $H * $Scale); $g.Dispose(); $z.Save($out); $z.Dispose() } else { $b.Save($out) }
$b.Dispose(); $out
