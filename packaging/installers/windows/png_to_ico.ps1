# SPDX-License-Identifier: GPL-3.0-or-later
# ICO container with embedded PNG, without external image tools.
param([Parameter(Mandatory=$true)][string]$Png, [Parameter(Mandatory=$true)][string]$Ico)
$bytes = [IO.File]::ReadAllBytes($Png)
$pngMagic = [byte[]](137,80,78,71,13,10,26,10)
for($i=0;$i -lt 8;$i++) { if($bytes[$i] -ne $pngMagic[$i]) { throw 'Not a PNG file' } }
function UInt32BE($a,$pos) { return (([uint32]$a[$pos] -shl 24) -bor ([uint32]$a[$pos+1] -shl 16) -bor ([uint32]$a[$pos+2] -shl 8) -bor [uint32]$a[$pos+3]) }
$w = UInt32BE $bytes 16
$h = UInt32BE $bytes 20
if ($w -lt 1 -or $h -lt 1 -or $w -gt 256 -or $h -gt 256) { throw 'PNG must be <=256x256 pixels for an ICO. Resize the logo to 256x256 first.' }
$out=[IO.File]::Create($Ico)
try {
  $bw=[IO.BinaryWriter]::new($out)
  $bw.Write([uint16]0);$bw.Write([uint16]1);$bw.Write([uint16]1)
  $bw.Write([byte]($w % 256));$bw.Write([byte]($h % 256));$bw.Write([byte]0);$bw.Write([byte]0)
  $bw.Write([uint16]1);$bw.Write([uint16]32)
  $bw.Write([uint32]$bytes.Length);$bw.Write([uint32]22);$bw.Write($bytes)
  $bw.Flush()
} finally { $out.Dispose() }
