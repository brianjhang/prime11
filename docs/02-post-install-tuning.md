# 02 — Post-Install Reversible Tuning (Bare-Metal & VM)

This guide applies to **all Windows 11 installs** (physical desktops, laptops, and VMs). It forms Layer 2 of Prime11: clean, reversible optimizations after first boot.

---

## 1. Finish Windows Update First

Before tuning, run **Windows Update** once and reboot so cumulative patches and baseline drivers settle cleanly.

*(If you are building a GPU Passthrough VM, see [04 — GPU Passthrough Guardrails](04-gpu-passthrough-notes.md) to block Windows Update from overwriting your GPU driver first.)*

---

## 2. Apply Safe, Reversible Tweaks with `optimizerDuck`

Download [optimizerDuck](https://github.com/itsfatduck/optimizerDuck) from its official GitHub Releases and run as Administrator. Stick to **Safe (green)** toggles—every toggle can be reverted individually:

| Category | Recommended Safe Settings | Bare-Metal Desktop / VM | Laptop |
|---|---|---|---|
| **Power / Hibernation** | Disable Hibernation & Fast Startup (`DisableAll` removes `hiberfil.sys`) | **Enable** (reclaims several GB of SSD space) | **Do NOT disable hibernation** — use `FastStartupOnly` so low-battery hibernate still protects your laptop |
| **AI** | Disable Recall, Click To Do, Copilot background tasks, set `WSAIFabricSvc` to Manual | Recommended | Recommended |
| **Privacy** | Disable telemetry, diagnostic advertising ID, tips & suggestions | Recommended | Recommended |
| **Experience / UI** | Remove menu/taskbar animation delays | Recommended | Recommended |
| **Customization** | Show file extensions, classic right-click menu, long paths, taskbar End Task | Recommended | Recommended |
| **GPU (Risky tab)** | Power-gating / experimental registry tweaks | **Skip** (especially dangerous on GPU passthrough VMs) | **Skip** |

---

## 3. Optional: Disable Microsoft Edge Background Prelaunch

If you primarily use another browser (e.g., Chrome or Firefox) and do not want Edge preloading WebView/browser processes in RAM at startup, run in an elevated PowerShell window:

```powershell
New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Force | Out-Null
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Name "StartupBoostEnabled" -Type DWord -Value 0
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Name "BackgroundModeEnabled" -Type DWord -Value 0
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Name "HubsSidebarEnabled" -Type DWord -Value 0

foreach ($svc in @("edgeupdate", "edgeupdatem", "MicrosoftEdgeElevationService")) {
    if (Get-Service -Name $svc -ErrorAction SilentlyContinue) {
        Set-Service -Name $svc -StartupType Manual
    }
}
```

In our 4 GB VM testing, disabling Edge prelaunch trimmed logged-in idle desktop memory from ~`2.3 GB` down to ~`2.0 GB` (reversing these keys restores default behavior).

---

## 4. Enable CompactOS & TRIM Disk Space

Run in an elevated PowerShell window to compress infrequently changed OS binaries and reclaim unused SSD blocks:

```powershell
compact.exe /compactos:always
Optimize-Volume -DriveLetter C -ReTrim -Verbose
```

On a clean `prime11-universal.json` 26H2 Pro install with updates applied, this brought `C:` used space down to **`18.4 GB`**.

---

## Bare-Metal Laptop Reminders

- Keep **Hibernation enabled** on laptops (`FastStartupOnly` instead of `DisableAll`) and avoid forcing a desktop "Ultimate Performance" power plan so battery life and sleep transitions stay healthy.
- Make sure you install your motherboard/laptop vendor chipset, Wi-Fi, and touchpad drivers from the official manufacturer page.
