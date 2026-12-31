# DramaGrid for Windows

You need a 64-bit Windows 10 or 11 PC, about 2 GB of free space and a license key from the community.

**Install or update:** open PowerShell from the Start menu, paste this line and press Enter.

```powershell
irm https://raw.githubusercontent.com/masavik5-a11y/dramagrid-download/main/install.ps1 | iex
```

It downloads the installer from this page, checks it, installs it and opens DramaGrid. You can read [the script](install.ps1) first. Only use this line from this page or from the community.

**Or by hand:** download the installer under [Releases](../../releases/latest). Windows warns you, because the app is new and not signed yet: **More info**, then **Run anyway**.

If Smart App Control is on, Windows may block the app. Please leave it on and wait for the signed version.

DramaGrid includes FFmpeg (ffmpeg.org), licensed under the GNU GPL version 3. Its license and where to get its complete source code are in the FFmpeg folder of the installation. DramaGrid itself is not covered by the GPL and is not open source.
