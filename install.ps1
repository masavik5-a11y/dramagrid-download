# Installs DramaGrid for this Windows user, or updates it. No administrator rights needed.
# It downloads a zip, checks that it is exactly the published file, unpacks it into your own
# user folder, makes a desktop icon and starts it. It changes no Windows setting.
# Your series, videos and keys live in another folder and are not touched by an update.

function Install-DramaGrid {
  $sha256 = '67f308db54bd9c745bc02184766df720c654ae80fea946a2750301cc785c126f'
  $url = 'https://github.com/masavik5-a11y/dramagrid-download/releases/download/v0.1.7-browser/DramaGrid-0.1.7-browser.zip'
  $programs = "$env:LOCALAPPDATA\Programs"
  $target = "$programs\DramaGridBrowser"
  $fresh = "$programs\DramaGridBrowser.new"
  $old = "$programs\DramaGridBrowser.old"
  $file = "$env:TEMP\DramaGrid-0.1.7-browser.zip"
  $start = "$target\Start DramaGrid.cmd"

  if ($env:PROCESSOR_ARCHITECTURE -ne 'AMD64') {
    Write-Host 'DramaGrid needs 64-bit Windows 10 or 11 on an Intel or AMD PC.' -ForegroundColor Red
    return
  }
  if (Get-Process node, postgres -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$target\*" }) {
    Write-Host 'DramaGrid is open. Type  close  in its window first, then paste the line again.' -ForegroundColor Yellow
    return
  }

  $ready = (Test-Path $file) -and ((Get-FileHash $file -Algorithm SHA256).Hash -eq $sha256)
  if (-not $ready) {
    Write-Host 'Downloading DramaGrid (about 364 MB)...'
    & "$env:SystemRoot\System32\curl.exe" -L --fail --retry 3 --progress-bar -o $file $url
    if (($LASTEXITCODE -ne 0) -or ((Get-FileHash $file -Algorithm SHA256).Hash -ne $sha256)) {
      Write-Host 'The download did not work, so nothing was changed. Paste the line again.' -ForegroundColor Red
      return
    }
  }

  Write-Host 'The file is right. Unpacking...'
  # an update that was cut off half-way: the old program goes back first
  if ((Test-Path $old) -and -not (Test-Path $target)) { Rename-Item $old $target }
  Remove-Item $fresh, $old -Recurse -Force -ErrorAction SilentlyContinue
  New-Item -ItemType Directory -Force $fresh | Out-Null
  & "$env:SystemRoot\System32\tar.exe" -x -f $file -C $fresh --strip-components 1
  if ($LASTEXITCODE -ne 0) {
    Remove-Item $fresh -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host 'Unpacking did not work, so nothing was changed. Is there about 2 GB of free space?' -ForegroundColor Red
    return
  }
  if (Test-Path $target) {
    Rename-Item $target $old -ErrorAction SilentlyContinue
    if (Test-Path $target) {
      Remove-Item $fresh -Recurse -Force -ErrorAction SilentlyContinue
      Write-Host 'The old version is still in use. Restart the PC, then paste the line again.' -ForegroundColor Red
      return
    }
  }
  Rename-Item $fresh $target
  if (-not (Test-Path $start)) {
    if (Test-Path $old) { Rename-Item $old $target -ErrorAction SilentlyContinue }
    Write-Host 'DramaGrid could not be put in place. Paste the line again.' -ForegroundColor Red
    return
  }
  Remove-Item $old, $file -Recurse -Force -ErrorAction SilentlyContinue

  # the desktop icon; where Windows does not let a script make one, a small start file
  $desktop = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Shell Folders').Desktop
  try {
    $link = (New-Object -ComObject WScript.Shell).CreateShortcut("$desktop\DramaGrid (browser).lnk")
    $link.TargetPath = $start
    $link.WorkingDirectory = $target
    $link.IconLocation = "$target\dramagrid.ico"
    $link.Save()
  } catch {
    Set-Content "$desktop\DramaGrid (browser).cmd" '@start "" "%LOCALAPPDATA%\Programs\DramaGridBrowser\Start DramaGrid.cmd"' -Encoding Ascii
  }

  Write-Host 'Done. DramaGrid starts in a new window and opens in your browser.' -ForegroundColor Green
  Write-Host 'Next time, use the icon "DramaGrid (browser)" on your desktop.'
  Start-Process $start
}

Install-DramaGrid
