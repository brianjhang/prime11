<p align="center">
  <img src="assets/prime11-banner.png" alt="Prime11 — 兩層式、可還原的 Windows 11 Pro 藍圖" width="760" />
</p>

<p align="center">
  <a href="README.md">English</a> | <strong>繁體中文</strong>
</p>

<p align="center">
  <strong>一套兩層式、可還原的 Windows 11 Pro（26H2）精簡與虛擬機母盤方案——兼顧輕量與穩定，不把系統更新、驅動與日用能力拆壞。</strong>
</p>

> **本專案不提供任何 Windows ISO 檔或非官方啟用工具。**
> Prime11 僅提供純文字 JSON 配方、選配的 VirtIO 驅動注入腳本與實測指南；請自行從微軟官方下載原版 Windows 11 ISO 離線建置，並使用合法 Windows 授權。

---

## 快速上手（3 步驟完成）

適用於**實體桌機、筆電、VMware、Hyper-V、VirtualBox 與 Proxmox VE**，並支援**微軟官方任意語系 Windows 11 ISO**（繁中 `zh-TW`、英文 `en-US`、簡中 `zh-CN`、日韓文等皆通用）：

1. **下載本專案**：點擊右上角 **`Code` → `Download ZIP`**（或 `git clone`）解壓，取得 `recipes/` 內的三份 `.json` 配方。
2. **準備 3 個官方檔案**：
   - 微軟官方 **Windows 11 ISO**（任意語系；已於 26H2 Build `26300` 驗證）
   - [Tiny11 Builder](https://github.com/ntdevlabs/tiny11builder/releases)（`v0.2.0+`）
   - [optimizerDuck](https://github.com/itsfatduck/optimizerDuck/releases)
3. **依序執行兩層**：
   - **第 1 層（製作精簡 ISO）**：掛載微軟官方 Windows 11 ISO → 開啟 `Tiny11Builder.exe` → 點選 **`Custom` → `Load recipe`** 載入 `recipes/prime11-universal.json` → 選擇 **Windows 11 專業版（Pro）** → 按下 **Build** 產出 ISO。
     *(實體桌機、筆電、VMware、Hyper-V 用戶連腳本都不用跑！僅 Proxmox VE / KVM 用戶可於此步驟前選跑 [`scripts/stage-virtio.ps1`](scripts/stage-virtio.ps1) 預裝 VirtIO 驅動。)*
   - **第 2 層（安裝後安全調優）**：用產出的 ISO 裝好 Windows 11 Pro → 執行 `optimizerDuck.exe`，依 [02 — 安裝後可還原調優](docs/02-post-install-tuning.md) 勾選安全綠燈項即可完成。

---

## 為什麼做 Prime11？

坊間多數 Windows 11 極限精簡版最容易踩的坑，不是「不夠輕」，而是「砍過頭」——把系統元件庫（`WinSxS`）、Windows Update、音效、原生輸入法（IME）或 32 位元相容層（`SysWOW64`）整個拆掉。剛裝完確實很小，但一遇到系統更新、顯示卡驅動、Steam 或日常工具就開始報錯。

Prime11 把流程拆成**兩層**：

1. **安裝前（溫和瘦身、全語系通用）**：移除預載垃圾應用與安裝摩擦，完整保留 `WinSxS`、更新機制、原生語系輸入法與遊戲基礎。
2. **安裝後（步驟級可還原調優）**：只套用透明、每步皆可單獨還原的安全項目（桌機／虛擬機關閉休眠檔、減少背景 AI 與遙測常駐、關閉 Edge 背景預載），不把系統賭在來路不明的批次檔上。

---

## 三級配方對照（`recipes/`）

開啟 `Tiny11Builder.exe` 點選 **`Custom` → `Load recipe`** 即可直接載入：

| 配方檔案 | 等級定位 | 保留 `WinSxS` 與系統更新 | 保留原生輸入法與 32-bit（`SysWOW64`） | 適用場景 |
|---|---|---|---|---|
| [`prime11-universal.json`](recipes/prime11-universal.json) | **黃金全能版（預設主力）** | 保留 | 保留 | 日常桌機／筆電、獨顯遊戲機、通用虛擬機母盤 |
| [`prime11-lean.json`](recipes/prime11-lean.json) | **精瘦測試版** | 保留 | 保留 | 輕量測試虛擬機、AI Agent 沙盒（移除 Xbox、印表機驅動庫與延伸媒體，保留 Defender 與 WebView2） |
| [`prime11-nano-core.json`](recipes/prime11-nano-core.json) | **極限免洗版** | **不保留**（Core 引擎，不可更新維護） | **保留**（保留原版語系核心 IME 與 32 位元相容層） | 僅供 2–3 GB RAM 一次性免洗沙盒，但仍需要中文／各國輸入法與 32 位元程式相容性 |

> **什麼是「32-bit（`SysWOW64`）」？**
> 現代 Windows 11 雖是 64 位元系統，但大量常見軟體、Steam 元件、舊款單機遊戲與工具程式仍屬於 32 位元（`x86`）。保留 `SysWOW64` 相容層能避免這類程式一打開就閃退。

---

## 參考驗證基準（Reference Baseline）

於標準 KVM/QEMU + NVMe 虛擬化環境，以 `prime11-universal.json` 建置 **Windows 11 Pro 26H2（`26300.10248`）** 並套用 `optimizerDuck` 安全項之參考觀測值：

| 項目 | 參考基準值 | 測試條件 |
|---|---|---|
| **ISO 體積** | 較官方原版縮減約 `25%`（`Recovery` ESD） | 實際大小依來源語系與收錄版本而異 |
| **冷開機至就緒** | **約 6 秒** | 無獨顯虛擬機範本（`4 vCPU`、`4 GB RAM`、`balloon: 0`、NVMe） |
| **系統碟（`C:`）實佔** | **約 18.4 GB** | 含 Windows Update、VirtIO 驅動、`CompactOS`、關閉休眠與 `ReTrim` |
| **待機記憶體** | **約 0.9 GB**（未登入背景）／ **約 2.0 GB**（登入桌面） | `4 GB` 虛擬機開啟工作管理員與設定，已關 Edge 背景預載 |
| **獨顯直通穩定度** | 3A 基準測試後 **0 筆顯示驅動／核心錯誤** | `4 vCPU / 16 GB RAM`、獨立 PCIe 顯卡直通、WHQL 驅動、1080p 光追測試 |

*實際效能與體積會隨硬體規格、儲存媒體、驅動程式與 Windows 累積更新而異。*

---

## 進階指南（`docs/`）

依你的環境挑著看即可：

1. **所有使用者必看（實體桌機／筆電／各式虛擬機）**：
   - [01 — 建置 Prime11 安裝 ISO（預設單版 Pro）](docs/01-build-iso-guide.md)
   - [02 — 安裝後可還原調優（`optimizerDuck` 安全綠燈清單）](docs/02-post-install-tuning.md)
2. **Proxmox VE / KVM 使用者（選讀）**：
   - [03 — Proxmox VE 唯讀母盤 Template 與秒開 Linked Clone 指南](docs/03-proxmox-template.md)（搭配 [`scripts/stage-virtio.ps1`](scripts/stage-virtio.ps1)）
3. **虛擬機顯卡直通遊戲玩家（選讀）**：
   - [04 — 顯示卡直通防踩坑與穩定度驗證筆記](docs/04-gpu-passthrough-notes.md)

---

## 上游開源致謝

- [ntdevlabs/tiny11builder](https://github.com/ntdevlabs/tiny11builder) — 基於官方 DISM 的離線 Windows 11 精簡建置器
- [itsfatduck/optimizerDuck](https://github.com/itsfatduck/optimizerDuck) — 透明、步驟級可還原的 Windows 系統調優工具
- [virtio-win/virtio-win-pkg-scripts](https://github.com/virtio-win/virtio-win-pkg-scripts) — KVM / Proxmox VE 簽章 VirtIO Windows 驅動

---

## 授權

[MIT](LICENSE)（僅涵蓋本倉庫之配方、腳本與文件；Microsoft Windows 為微軟公司註冊商標）。
