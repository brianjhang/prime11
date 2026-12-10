# 04 — GPU Passthrough Guardrails & Stability Notes

This optional guide covers practical guardrails for running **Prime11 (Windows 11 Pro 26H2)** inside a Proxmox VE / KVM virtual machine with dedicated PCIe GPU passthrough for gaming or GPU workloads.

---

## 1. Clone Cleanly Before Passing Through a GPU

- Start from a **Full Clone** of your clean no-GPU Prime11 template (keep your base template GPU-free).
- Take a clean **pre-GPU snapshot** before attaching `hostpci0` so you can always roll back in seconds.
- Never run two VMs sharing the same physical PCIe GPU at the same time.

---

## 2. Block Windows Update From Overwriting GPU Drivers

One of the most common causes of GPU passthrough `Code 43` / `Code 31` errors on Windows 11 is Windows Update silently replacing your vendor WHQL GPU driver in the background. Apply these policies **before** attaching the GPU:

```powershell
New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" -Force | Out-Null
New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" -Force | Out-Null
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" -Name "ExcludeWUDriversInQualityUpdate" -Type DWord -Value 1
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" -Name "AUOptions" -Type DWord -Value 2
```

---

## 3. Recommended Passthrough Checklist

- **CPU**: `host,hidden=1`
- **Memory**: `16384 MB` or `32768 MB`, with **`balloon: 0`**
- **Display**: `vga: none` once your GPU driver and remote streaming client (e.g., Parsec or Sunshine + Moonlight) or physical monitor are configured
- **Do NOT touch Risky GPU power tweaks**: Avoid enabling experimental/risky GPU power-gating registry tweaks in `optimizerDuck` or third-party scripts when passing through a PCIe GPU.
- **Remote Gaming Tip**: Use low-latency GPU streaming (such as Parsec or Moonlight/Sunshine) or a physical monitor connected directly to the GPU rather than Windows RDP when launching DirectX 12 / Vulkan games—RDP attaches a virtual display adapter that can block hardware 3D acceleration or cap frame rates.
- **Let the GPU driver installer finish uninterrupted**: Do not interrupt or force-reboot mid-installation, as partial user-space components (e.g., companion software / DVR / VR DLLs) can end up corrupted (`0xc000012f`) even while the core kernel driver loads.

---

## 4. Reference Stability Verification Checklist

When validating a newly configured Prime11 GPU passthrough VM, verify the following four checkpoints:

1. **Cold Reboot Persistence**: Perform a clean guest shutdown → wait 5 seconds → power back on. Confirm Device Manager reports `Status = OK` (`Code 0`) with full VRAM detected.
2. **3D Load Run**: Run a demanding DirectX 12 / Vulkan benchmark or modern 3A title for at least several minutes under full GPU load.
3. **Zero Driver / TDR Errors**: Inspect the Windows System Event Log afterward for Display, TDR (`Event ID 4101`), PCI, or WHEA warnings/errors—a healthy setup should report `0`.
4. **Zero LiveKernelReports Dumps**: Confirm no new crash dumps (`117` / `141` / `1B0`) appear under `C:\Windows\LiveKernelReports`.

In reference validation on a fresh `prime11-universal.json` Windows 11 Pro 26H2 (`26300.10248`) VM with discrete PCIe GPU passthrough (`4 vCPU`, `16 GB RAM`, WHQL driver), all four checkpoints passed cleanly after a `1080p` ray-traced 3A benchmark run (`Code 0`, `0` System Event Log errors, `0` LiveKernelDumps).
