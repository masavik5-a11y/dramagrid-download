# DramaGrid

DramaGrid runs on your own PC and opens in your browser. You need a license key from the DramaGrid community on Skool.

## Install (Windows 10 or 11, 64-bit, about 2 GB free)

1. Open the Start menu, type **PowerShell** and open it. Not as administrator.
2. Paste this line and press Enter:

```powershell
irm https://raw.githubusercontent.com/masavik5-a11y/dramagrid-download/main/install.ps1 | iex
```

3. A second window opens, then your browser. Keep that window open while you work.
4. Paste your license key. Then add your own Claude and Kie keys under **Connections**.

Only use this line from here or from the DramaGrid community. Never paste lines from strangers into PowerShell.

## Every day

- **Start:** the icon **DramaGrid (browser)** on your desktop. An old browser tab or a bookmark does not start it.
- **Close:** type `close` in the DramaGrid window and press Enter. Please don't use the X.
- **Backup:** type `backup` in that window. **Restore:** type `restore`.
- **Update:** close DramaGrid and paste the install line again. Your series and keys stay.
- **Keep the PC awake** while videos are being made.

Everything you make stays on your PC, in `%LOCALAPPDATA%\DramaGridBrowser`. Don't delete that folder. Finished episodes are in `Videos\DramaGrid`.

## Something does not work?

Type `report` in the DramaGrid window. It saves a small file in your Documents, with no keys and nothing of your series. Send it in the community with a screenshot.

DramaGrid includes FFmpeg (ffmpeg.org), licensed under the GNU GPL version 3. FFmpeg is a separate program that DramaGrid runs to export videos. Its licence and where to get its complete source code are in the FFmpeg folder of the installation. DramaGrid itself is not covered by the GPL.
