# DramaGrid setup for Windows 10 and 11 (64-bit).
# It downloads the installer, checks that it is exactly the published file, installs it
# for your Windows user only (no administrator rights) and opens DramaGrid.
# Only basic commands on purpose, so that you can read what it does.

function Install-DramaGrid {
  $version = '0.1.7'
  $sha256 = '957b8049c9243eaf44024daf51f1c9fdcb4c800f2eb4f33bfc08a0cb9cb58f76'
  $url = "https://github.com/masavik5-a11y/dramagrid-download/releases/download/v$version/DramaGrid-$version-setup.exe"
  $folder = "$env:TEMP\dramagrid-setup"
  $file = "$folder\DramaGrid-$version-setup.exe"
  $app = "$env:LOCALAPPDATA\Programs\dramagrid-local\DramaGrid.exe"

  if ($env:PROCESSOR_ARCHITECTURE -ne 'AMD64') {
    Write-Host 'DramaGrid needs 64-bit Windows 10 or 11 on an Intel or AMD PC. If you opened "PowerShell (x86)", open the normal one.' -ForegroundColor Red
    return
  }
  if (Get-Process DramaGrid -ErrorAction SilentlyContinue) {
    Write-Host 'DramaGrid is open. Close it, then paste the line again.' -ForegroundColor Yellow
    return
  }
  $policy = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\CI\Policy' -ErrorAction SilentlyContinue
  $smartAppControl = $policy.VerifiedAndReputablePolicyState -eq 1

  New-Item -ItemType Directory -Force $folder | Out-Null
  $ready = (Test-Path $file) -and ((Get-FileHash $file -Algorithm SHA256).Hash -eq $sha256)
  if (-not $ready) {
    Write-Host "Downloading DramaGrid $version (463 MB)..."
    & "$env:SystemRoot\System32\curl.exe" -L --fail --retry 3 --progress-bar -o $file $url
    if ($LASTEXITCODE -ne 0) {
      Write-Host 'The download did not work. Check your internet connection and paste the line again.' -ForegroundColor Red
      return
    }
    if ((Get-FileHash $file -Algorithm SHA256).Hash -ne $sha256) {
      Remove-Item $file -Force
      Write-Host 'The downloaded file is not the published one, so nothing was installed. Paste the line again.' -ForegroundColor Red
      return
    }
  }

  Write-Host 'The file is right. Installing, this takes about a minute...'
  $code = $null
  try {
    $setup = Start-Process $file -ArgumentList '/S' -PassThru -Wait -ErrorAction Stop
    $code = $setup.ExitCode
    if (($code -eq 0) -and (Test-Path $app)) {
      Start-Process $app -ErrorAction Stop
      Remove-Item $file -Force -ErrorAction SilentlyContinue
      Write-Host "DramaGrid $version is installed and opening now. You also find it in the Start menu." -ForegroundColor Green
      return
    }
    $reason = "exit code $code"
  } catch {
    $reason = "$_"
  }

  Write-Host "Windows did not let DramaGrid install or start: $reason" -ForegroundColor Red
  if ($smartAppControl) {
    Write-Host 'Smart App Control is on, on this PC. It blocks apps that are not signed yet, and DramaGrid is not signed yet.' -ForegroundColor Yellow
    Write-Host 'Please leave it on and wait for the signed version, or use another PC.' -ForegroundColor Yellow
  }
  Write-Host 'Please send a screenshot of this window in the community.'
}

Install-DramaGrid
