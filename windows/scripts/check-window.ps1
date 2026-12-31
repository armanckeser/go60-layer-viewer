# Opens the app with a simulated keyboard, waits until the Go60 is drawn, and
# saves a screenshot. Fails when the app closes, freezes or stays empty.
param([string]$Exe, [string]$Keymap, [string]$Screenshot)

Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$bounds = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds

function Get-Screen {
  $image = New-Object System.Drawing.Bitmap $bounds.Width, $bounds.Height
  [System.Drawing.Graphics]::FromImage($image).CopyFromScreen($bounds.Location, [System.Drawing.Point]::Empty, $bounds.Size)
  $image
}

# Only the drawn Go60 has this dark blue: its two touchpads
function Test-Drawn($image) {
  $count = 0
  for ($x = 0; $x -lt $image.Width; $x += 10) {
    for ($y = 0; $y -lt $image.Height; $y += 10) {
      $p = $image.GetPixel($x, $y)
      if ($p.R -eq 24 -and $p.G -eq 32 -and $p.B -eq 44) { $count++ }
    }
  }
  $count -gt 60
}

$app = Start-Process -PassThru $Exe -ArgumentList "--simulate", "--hud", $Keymap
$clock = [Diagnostics.Stopwatch]::StartNew()
$drawn = $false
while (-not $drawn -and $clock.Elapsed.TotalSeconds -lt 60) {
  Start-Sleep -Milliseconds 500
  $app.Refresh()
  if ($app.HasExited) { throw "The app closed by itself with code $($app.ExitCode)" }
  $image = Get-Screen
  $drawn = Test-Drawn $image
}
$image.Save($Screenshot)
$app.Refresh()
$responding = $app.Responding
Stop-Process $app
if (-not $drawn) { throw "The window is still empty after 60 seconds" }
if (-not $responding) { throw "The app is frozen" }
"Drawn after $([Math]::Round($clock.Elapsed.TotalSeconds, 1)) seconds"
