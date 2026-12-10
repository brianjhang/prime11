# 01 — Build Your Prime11 ISO (Windows 11 Pro)

This guide works for **bare-metal PCs, laptops, VMware, Hyper-V, VirtualBox, and Proxmox VE**. It is completely language-agnostic—use any official Microsoft Windows 11 ISO language (`en-US`, `zh-TW`, `zh-CN`, `ja-JP`, etc.).

---

## Prerequisites

1. **A Windows 10/11 build machine** (physical or temporary VM) with ~25 GB free disk space.
2. **An official Microsoft Windows 11 ISO** (tested with **Windows 11 26H2, Build `26300`**; 24H2/25H2 also supported by `Tiny11 Builder`).
3. **[Tiny11 Builder](https://github.com/ntdevlabs/tiny11builder) (`v0.2.0+`)** from its official GitHub Releases.
4. *(Proxmox VE / KVM users only)* Official RedHat `virtio-win.iso` from [virtio-win](https://github.com/virtio-win/virtio-win-pkg-scripts) if you want VirtIO storage & network drivers baked into the ISO.

---

## Step 1: Identify Your Windows 11 Pro Edition Index

Mount your official Microsoft Windows 11 ISO (assume drive `D:`) and run in an elevated PowerShell window:

```powershell
dism /Get-WimInfo /WimFile:D:\sources\install.wim
# If your ISO uses ESD instead of WIM:
# dism /Get-WimInfo /WimFile:D:\sources\install.esd
```

Note the **Index** number for **Windows 11 Pro** (this varies by language and release—commonly `3` or `6`).

---

## Step 2 *(Optional — Proxmox VE / KVM Only)*: Pre-Inject VirtIO Drivers

> **Physical PC, Laptop, VMware, and Hyper-V users: skip directly to Step 3.**

If you run Proxmox VE or KVM, mount both your Windows 11 ISO (e.g., `D:`) and `virtio-win.iso` (e.g., `E:`), then run [`scripts/stage-virtio.ps1`](../scripts/stage-virtio.ps1) as Administrator:

```powershell
.\scripts\stage-virtio.ps1 -WinIsoDrive "D:" -VirtioDrive "E:" -EditionIndex 6
```

*(Replace `6` with the Pro index you found in Step 1.)*

This extracts only your chosen Pro edition into `C:\Prime11Src` and injects the 7 essential `w11\amd64` VirtIO drivers (`vioscsi`, `viostor`, `NetKVM`, `Balloon`, `vioserial`, `qxldod`, `fwcfg`) into both `boot.wim` and `install.wim` (~15 MB compressed overhead, zero effect on bare-metal installs).

---

## Step 3: Build the ISO in Tiny11 Builder

1. Launch `Tiny11Builder.exe` as Administrator.
2. Select **Custom** mode → **Load recipe** → pick one of the recipes in `recipes/`:
   - `prime11-universal.json` — Recommended default (full updates, gaming, daily use).
   - `prime11-lean.json` — Lighter VM/testing profile (keeps updates, Defender, WebView2; drops Xbox & printer drivers).
   - `prime11-nano-core.json` — Disposable sandbox only (non-serviceable Core engine; preserves native IME & 32-bit `SysWOW64`).
3. Set **Source Path**:
   - **Standard users**: Point to your mounted official ISO drive (e.g. `D:`) and choose your **Windows 11 Pro** index.
   - **VirtIO-staged users**: Point to `C:\Prime11Src` and select **Index `1`**.
4. Confirm **Compression** is set to `Recovery` (ESD) for the smallest ISO size, choose an output path (e.g., `C:\Prime11Out\Prime11-26H2-Pro.iso`), and click **Build**.

---

## Step 4: Install

- **Physical PC / Laptop**: Write the output ISO to a USB flash drive with [Rufus](https://rufus.ie/). If installing on older hardware without TPM 2.0, enable Rufus's hardware-check bypass prompt; on modern PCs keep defaults.
- **VM**: Attach the ISO as a virtual CD-ROM and install normally (Proxmox VE users who ran Step 2 will see VirtIO SCSI disks immediately with no extra driver ISO needed).
- **Licensing**: Activate with your own legitimate Windows 11 Pro license (or retail/digital entitlement).

Next: [02 — Post-Install Reversible Tuning](02-post-install-tuning.md).
