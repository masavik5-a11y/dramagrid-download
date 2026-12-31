# TRIAL, for testing only: DramaGrid in your browser, for PCs where Windows blocks the app.
# It downloads a zip, checks that it is exactly the published file, unpacks it into your own
# user folder (no administrator rights) and starts it. It changes no Windows setting.

function Install-DramaGridBrowser {
  $sha256 = '20cf2c1e0eeb883c44a092a2cdf13dd092665682b772b3518cc028c4c0f2dde2'
  $url = 'https://github.com/masavik5-a11y/dramagrid-download/releases/download/browser-trial-1/DramaGrid-browser-trial.zip'
  $programs = "$env:LOCALAPPDATA\Programs"
  $target = "$programs\DramaGridBrowser"
  $file = "$env:TEMP\DramaGrid-browser-trial.zip"

  if ($env:PROCESSOR_ARCHITECTURE -ne 'AMD64') {
    Write-Host 'DramaGrid needs 64-bit Windows 10 or 11 on an Intel or AMD PC.' -ForegroundColor Red
    return
  }
  if (Get-Process node -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$target\*" }) {
    Write-Host 'DramaGrid is open. Type  close  in its window first, then paste the line again.' -ForegroundColor Yellow
    return
  }
  $ready = (Test-Path $file) -and ((Get-FileHash $file -Algorithm SHA256).Hash -eq $sha256)
  if (-not $ready) {
    Write-Host 'Downloading DramaGrid, browser trial (431 MB)...'
    & "$env:SystemRoot\System32\curl.exe" -L --fail --retry 3 --progress-bar -o $file $url
    if (($LASTEXITCODE -ne 0) -or ((Get-FileHash $file -Algorithm SHA256).Hash -ne $sha256)) {
      Write-Host 'The download did not work, so nothing was installed. Paste the line again.' -ForegroundColor Red
      return
    }
  }
  Write-Host 'The file is right. Unpacking...'
  New-Item -ItemType Directory -Force $target | Out-Null
  & "$env:SystemRoot\System32\tar.exe" -x -f $file -C $target --strip-components 1
  if ($LASTEXITCODE -ne 0) {
    Write-Host 'Unpacking did not work. Is there about 2 GB of free space?' -ForegroundColor Red
    return
  }
  Remove-Item $file -Force -ErrorAction SilentlyContinue
  Write-Host 'Starting DramaGrid in a new window. Your browser opens by itself.' -ForegroundColor Green
  Write-Host "To start it again later, open this file: $target\Start DramaGrid.cmd"
  Start-Process "$target\Start DramaGrid.cmd"
}

Install-DramaGridBrowser
