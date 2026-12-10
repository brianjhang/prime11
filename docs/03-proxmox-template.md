# 03 — Proxmox VE Read-Only Template & Linked Clone Guide

This guide is specifically for **Proxmox VE / KVM** users who want a fast, disposable Windows 11 Pro template for AI Agent testing, QA sandboxes, or lab environments.

---

## 1. Recommended Baseline VM Hardware (No GPU)

Create a clean Windows 11 VM with no PCIe passthrough attached:

- **BIOS**: `OVMF (UEFI)` + EFI Disk (`4M`, pre-enrolled keys) + TPM `v2.0`
- **Machine**: `q35`
- **CPU**: `host`, `4` cores (adjust as needed)
- **Memory**: `4096 MB` (or `6144 MB`)
- **Ballooning Device**: **Unchecked (`balloon: 0`)** — *see important pitfall below*
- **Display**: `VirtIO-GPU` (`vga: virtio`)
- **SCSI Controller**: `VirtIO SCSI single`
- **Hard Disk**: `64 GB` on `local-lvm` / thin storage, **`Discard = on`**, **`SSD emulation = on`**, **`IO thread = on`**
- **Network**: `VirtIO (paravirtualized)`
- **QEMU Guest Agent**: Enabled (`agent: enabled=1`)

### Important Pitfall: Why `balloon: 0` Matters

When your Proxmox host exceeds ~80% total memory utilization, Proxmox's dynamic memory ballooning inflates the `VirtIO Balloon` driver inside Windows to reclaim RAM. Inside Windows Task Manager, this shows up as a huge **Non-paged pool** (~1.5–2 GB), making a 4 GB VM look like it is stuck at 90% RAM usage even when idle.

Setting **`balloon: 0`** eliminates this artifact immediately (in our test, Non-paged pool dropped to ~`174 MB` and logged-in desktop RAM settled at ~`2.0 GB`).

---

## 2. Install & Prepare Inside the VM

1. Attach your VirtIO-injected Prime11 ISO (built with [`scripts/stage-virtio.ps1`](../scripts/stage-virtio.ps1)) — Windows Setup detects the VirtIO SCSI disk automatically.
2. Complete installation, install **QEMU Guest Agent** (`guest-agent\qemu-ga-x86_64.msi` from `virtio-win.iso`), and finish [02 — Post-Install Reversible Tuning](02-post-install-tuning.md).
3. *(Optional)* Enable Remote Desktop (RDP) so every future clone is immediately reachable without opening noVNC:

```powershell
Set-ItemProperty -Path "HKLM:\System\CurrentControlSet\Control\Terminal Server" -Name "fDenyTSConnections" -Value 0
Set-ItemProperty -Path "HKLM:\System\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" -Name "UserAuthentication" -Value 1
Enable-NetFirewallRule -Name "RemoteDesktop-UserMode-In-TCP","RemoteDesktop-UserMode-In-UDP"
```

4. Clean temporary folders, run TRIM to shrink thin-provisioned blocks, and **shut down cleanly** (do not force-stop):

```powershell
Remove-Item "C:\Windows\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item "$env:LOCALAPPDATA\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue
Optimize-Volume -DriveLetter C -ReTrim -Verbose
```

5. Detach any mounted ISO (`ide2: none,media=cdrom`) and convert the VM into a read-only template:

```bash
qm template <VMID>
```

---

## 3. Daily Usage: Disposable Sandboxes in Seconds

- Right-click your Prime11 Template in Proxmox VE → **Clone** → select **Linked Clone**.
- Proxmox creates a Copy-on-Write overlay in a few seconds with almost zero extra disk usage.
- Boot the clone, let your AI Agent or test suite install software, modify settings, or run risky tests.
- When finished, **delete the cloned VM**—your underlying read-only Template remains 100% untouched.

*(Note: Changes made inside the clone's own virtual `C:` drive vanish when you delete the VM; files written to external SMB/NAS network shares are outside the VM sandbox and persist on the share.)*

---

## Reference Template Baseline

- **Cold boot to QEMU Guest Agent ready**: `~6 seconds`
- **C: drive used**: `~18.4 GB` (`~44.4 GB` free on a `64 GB` disk)
- **Pre-login background RAM**: `~0.9 GB`
- **Logged-in desktop RAM (4 GB VM)**: `~2.0 GB`
