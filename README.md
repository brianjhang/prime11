<p align="center">
  <img src="assets/prime11-banner.png" alt="Prime11 — Two-Layer, Reversible Windows 11 Pro Blueprint" width="760" />
</p>

<p align="center">
  <strong>English</strong> | <a href="README.zh-TW.md">繁體中文</a>
</p>

<p align="center">
  <strong>A two-layer, reversible Windows 11 Pro (26H2) debloat &amp; VM template blueprint — lightweight without breaking updates, drivers, or daily usability.</strong>
</p>

> **No Windows ISOs or activation tools are distributed here.**
> Prime11 provides open-source JSON recipes, an optional VirtIO staging script, and tested playbooks. Build your own image offline from an official Microsoft Windows 11 ISO and activate with a legitimate Windows license.

---

## Quick Start (3 Steps)

Works on **bare-metal PCs, laptops, VMware, Hyper-V, VirtualBox, and Proxmox VE** with **any official Microsoft Windows 11 ISO language** (`en-US`, `zh-TW`, `zh-CN`, `ja-JP`, etc.):

1. **Download this repository**: Click **`Code` → `Download ZIP`** (or `git clone`) and extract it to get the recipes in `recipes/`.
2. **Prepare 3 official downloads**:
   - Official **Microsoft Windows 11 ISO** (any language; verified on 26H2 Build `26300`)
   - [Tiny11 Builder](https://github.com/ntdevlabs/tiny11builder/releases) (`v0.2.0+`)
   - [optimizerDuck](https://github.com/itsfatduck/optimizerDuck/releases)
3. **Run the two layers**:
   - **Layer 1 (Build ISO)**: Mount your Windows 11 ISO → open `Tiny11Builder.exe` → choose **Custom → Load recipe** → pick `recipes/prime11-universal.json` → select **Windows 11 Pro** → click **Build**.
     *(Physical PC, laptop, VMware, and Hyper-V users do not need any PowerShell script. Only Proxmox VE / KVM users optionally run [`scripts/stage-virtio.ps1`](scripts/stage-virtio.ps1) before this step to bake in VirtIO drivers.)*
   - **Layer 2 (Post-install tuning)**: Install Windows 11 Pro from your newly built ISO → run `optimizerDuck.exe` and apply only the safe green toggles in [02 — Post-Install Tuning](docs/02-post-install-tuning.md).

---

## Why Prime11?

Most Windows 11 "ultra-lite" builds fail in the same way: they strip too deep—ripping out the component store (`WinSxS`), Windows Update, audio, native input methods (IME), or the 32-bit compatibility layer (`SysWOW64`). The result boots small on day one, then breaks when you need security updates, GPU drivers, Steam, or everyday apps.

Prime11 separates the problem into **two clean layers**:

1. **Build-time (Pre-install, mild & language-agnostic)**: Removes preinstalled bloat, telemetry defaults, and OOBE friction while keeping `WinSxS`, Windows Update, native IME, and gaming foundations intact.
2. **Post-install (Reversible OS tuning)**: Applies only transparent, step-by-step reversible tweaks (disable hibernation on desktops/VMs, curb excess background AI/telemetry, turn off Edge prelaunch). Nothing is locked behind opaque, irreversible batch scripts.

---

## Three Recipe Tiers (`recipes/`)

Load any recipe directly in `Tiny11Builder.exe` via **Custom → Load recipe**:

| Recipe | Tier | Keeps `WinSxS` & Windows Update | Keeps Native IME & 32-bit (`SysWOW64`) | Best For |
|---|---|---|---|---|
| [`prime11-universal.json`](recipes/prime11-universal.json) | **Universal (Default)** | Yes | Yes | Daily drivers, gaming PCs, GPU passthrough VMs, general-purpose Proxmox / VMware templates |
| [`prime11-lean.json`](recipes/prime11-lean.json) | **Lean** | Yes | Yes | Lightweight Windows VMs for AI Agent sandboxes and software QA (removes Xbox, printer drivers, extra media; keeps Defender & WebView2) |
| [`prime11-nano-core.json`](recipes/prime11-nano-core.json) | **Nano-Core (Disposable)** | **No** (Core engine; non-serviceable) | **Yes** (keeps native IME + 32-bit compatibility) | Ultra-light disposable sandboxes (2–3 GB RAM) where you still need native CJK/IME input and 32-bit apps/tools |

> **What does "32-bit (`SysWOW64`)" mean?**
> Even on 64-bit Windows 11, many everyday tools, Steam components, legacy utilities, and older PC games are still 32-bit (`x86`). Keeping `SysWOW64` ensures those apps still run instead of crashing on launch.

---

## Reference Verification Baseline

Observed in a clean KVM/QEMU test environment on NVMe storage using **Windows 11 Pro 26H2 (`26300.10248`)** built from `prime11-universal.json` plus safe `optimizerDuck` tuning:

| Metric | Reference Result | Test Profile |
|---|---|---|
| **ISO footprint** | `~25%` smaller than stock ISO (`Recovery` ESD) | Depends on source ISO language and edition count |
| **Cold boot to Ready** | **~6 seconds** | No-GPU KVM template (`4 vCPU`, `4 GB RAM`, `balloon: 0`, NVMe) |
| **System disk (`C:`) used** | **~18.4 GB** | Post-Windows Update, VirtIO drivers, `CompactOS`, hibernation off, `ReTrim` |
| **Idle RAM (pre-login / desktop)** | **~0.9 GB** (pre-login) / **~2.0 GB** (desktop) | `4 GB` RAM VM with Task Manager & Settings open, Edge prelaunch disabled |
| **3D GPU passthrough check** | **Zero display / TDR errors** post-3A load | `4 vCPU / 16 GB RAM`, discrete PCIe GPU passthrough, WHQL driver, `1080p` Ray Tracing benchmark |

*Actual metrics vary by hardware, storage speed, drivers, and Windows cumulative updates.*

---

## Detailed Guides (`docs/`)

Pick only the guides that match your setup:

1. **Everyone (Bare-Metal PC, Laptop, or any VM)**:
   - [01 — Build Your Prime11 ISO](docs/01-build-iso-guide.md)
   - [02 — Post-Install Reversible Tuning (`optimizerDuck` Safe Checklist)](docs/02-post-install-tuning.md)
2. **Proxmox VE / KVM Users (Optional)**:
   - [03 — Proxmox VE Read-Only Template & Linked Clone Guide](docs/03-proxmox-template.md) (uses [`scripts/stage-virtio.ps1`](scripts/stage-virtio.ps1))
3. **GPU Passthrough Gaming Users (Optional)**:
   - [04 — GPU Passthrough Guardrails & Stability Notes](docs/04-gpu-passthrough-notes.md)

---

## Upstream Credits

- [ntdevlabs/tiny11builder](https://github.com/ntdevlabs/tiny11builder) — Offline DISM-based Windows 11 image builder (`v0.2.0+` recipe format)
- [itsfatduck/optimizerDuck](https://github.com/itsfatduck/optimizerDuck) — Transparent, reversible post-install Windows optimizer
- [virtio-win/virtio-win-pkg-scripts](https://github.com/virtio-win/virtio-win-pkg-scripts) — Signed Windows VirtIO drivers for KVM/Proxmox VE

---

## License

[MIT](LICENSE) — Recipes, scripts, and documentation only. Microsoft Windows is a trademark of Microsoft Corporation.
