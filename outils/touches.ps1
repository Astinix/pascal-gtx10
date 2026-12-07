# Touches et souris envoyees a la fenetre de larp (pour scripter des essais : menu F10, viser, sortir de la camera
# d'inactivite). Codes VK en hexa : Entree 0D, Echap 1B, fleches 25-28, F6 75 (recapturer la souris apres F10),
# F10 79, Z 5A, W 57. Maintenir >= 300 ms : le jeu tourne a ~20 img/s.
param([string]$Seq = 'd:5A,w:600,t:20,w:900,u:5A')
# Sequence clavier vers larp : d:VK (enfoncer), u:VK (relacher), t:VK (taper), w:ms (attendre), m:dx:dy:pas (souris relative, 15 ms par pas).
if (-not ('CB1.G' -as [type])) { Add-Type -TypeDefinition @'
using System; using System.Runtime.InteropServices;
namespace CB1 { public static class G {
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte sc, int f, IntPtr e);
  [DllImport("user32.dll")] public static extern void mouse_event(int f, int dx, int dy, int d, IntPtr e);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern uint MapVirtualKey(uint c, uint t);
  public static void K(int vk, bool up) { keybd_event((byte)vk, (byte)MapVirtualKey((uint)vk, 0), up ? 2 : 0, IntPtr.Zero); }
}}
'@ }
$p = Get-Process larp | Where-Object MainWindowHandle -ne 0 | Select-Object -First 1
if ([CB1.G]::GetForegroundWindow() -ne $p.MainWindowHandle) { [CB1.G]::K(0x12, $false); [CB1.G]::K(0x12, $true); [CB1.G]::SetForegroundWindow($p.MainWindowHandle) | Out-Null; Start-Sleep -Milliseconds 250 }
$held = @()
try {
  foreach ($a in $Seq.Split(',')) {
    $f = $a.Split(':')
    switch ($f[0]) {
      'd' { $v = [Convert]::ToInt32($f[1], 16); [CB1.G]::K($v, $false); $held += $v }
      'u' { $v = [Convert]::ToInt32($f[1], 16); [CB1.G]::K($v, $true); $held = @($held | Where-Object { $_ -ne $v }) }
      't' { $v = [Convert]::ToInt32($f[1], 16); [CB1.G]::K($v, $false); Start-Sleep -Milliseconds 80; [CB1.G]::K($v, $true) }
      'ld' { [CB1.G]::mouse_event(2, 0, 0, 0, [IntPtr]::Zero) }
      'lu' { [CB1.G]::mouse_event(4, 0, 0, 0, [IntPtr]::Zero) }
      'w' { Start-Sleep -Milliseconds ([int]$f[1]) }
      'm' { for ($i = 0; $i -lt [int]$f[3]; $i++) { [CB1.G]::mouse_event(1, [int]$f[1], [int]$f[2], 0, [IntPtr]::Zero); Start-Sleep -Milliseconds 15 } }
    }
  }
} finally { foreach ($v in $held) { [CB1.G]::K($v, $true) } }

