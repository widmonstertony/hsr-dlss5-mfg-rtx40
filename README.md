# Honkai: Star Rail (崩坏：星穹铁道) — DLSS 5 (Pre-SR) + Smooth Motion / Experimental DX12 4× MFG

Automated installer, dual `OptiScaler.ini` presets (**DX11 Stable** & **DX12 Experimental 4× MFG**), mode/proxy switcher, log checker, and one-click clean uninstaller for running **DLSS 5 Neural Rendering (Pre-SR)** and Frame Generation on **NVIDIA RTX 40 Series** GPUs in **Honkai: Star Rail (崩坏：星穹铁道)**.

Built on top of upstream [`ShyVortex/dlss-unlocked`](https://github.com/ShyVortex/dlss-unlocked) (`NR-v0.10.17` / `OptiScaler-NR-PreSR-MFG v0.10.17`). **No proprietary NVIDIA DLLs or large binaries are hosted in this repository**—the installer fetches the official upstream release archive directly at install time.

> [!CAUTION]
> **Anti-Cheat / Account Ban Risk Warning (反作弊与封号风险提示)**
> Honkai: Star Rail uses HoYoverse's kernel-level anti-cheat (**`HoYoKProtect.sys`** / `mhypbase.dll`).
> Injecting unsigned proxy DLLs (`dxgi.dll` / `winmm.dll`) and modified `nvngx_dlssnr.dll` into the game process carries a **real, non-zero risk of anti-cheat interception, crashes, or account ban**.
> - This project does **not** disable, tamper with, or bypass `HoYoKProtect`.
> - Use strictly at your own risk.

---

## Technical Architecture Note (Why Two Presets?)

Unlike DX12 + native DLSS-G titles, Honkai: Star Rail (`StarRail.exe`, Unity) natively runs on **DirectX 11 (`D3D11`)** with native **DLSS Super Resolution (`nvngx_dlss.dll`)**, and **no native Streamline / `nvngx_dlssg.dll`**.

Therefore this repository ships **two switchable presets** under `config/`:

| Preset | Graphics API | DLSS 5 Neural Rendering | Frame Generation | Stability |
| --- | --- | --- | --- | --- |
| **`OptiScaler.dx11-smoothmotion.ini`** *(Recommended)* | Native **DX11** | **DLSS 5 Pre-SR** via `Dx11Upscaler=dlss_12` DX11→DX12 bridge (`nvngx_dlssnr.dll` 310.9.16, `Preset=2` FP8, 1 pass) | **NVIDIA Smooth Motion (2×)** driver-level interpolation (`SmoothMotion=true`, native on RTX 40 with driver 571.86+) | Highest (no Unity DX12 shader glitches) |
| **`OptiScaler.dx12-4xmfg-exp.ini`** *(Experimental)* | Unity **`-force-d3d12`** | **DLSS 5 Pre-SR** (`Preset=2`, 1 pass) | **OptiScaler Upscaler → DLSS-G 4× MFG** (`FGInput=upscaler`, `FGOutput=dlssg`, `MfgUnlock=true`, `AdaMfgMaxFrames=3`, `InterpolationCount=3`, `HUDFix=true`) | Experimental (Unity `-force-d3d12` may exhibit visual/HUD quirks in Star Rail) |

*(Tip: If you stay on DX11 Stable for DLSS 5 Pre-SR and still want 3×/4× frame generation, you can disable `SmoothMotion` and pair it with an external capture-based frame generator such as Lossless Scaling LSFG.)*

---

## Requirements

- **GPU**: NVIDIA GeForce **RTX 40 Series** (Ada Lovelace)
- **Driver**: NVIDIA Game Ready Driver **616.64+** (tested on **621.47**)
- **Game**: Honkai: Star Rail PC client (with native DLSS Super Resolution enabled in Graphics Settings)
- **OS**: Windows 10 / 11 (64-bit)

## Quick Start

1. **Close Honkai: Star Rail completely.**
2. Double-click **`1_Install.bat`** (or run `powershell -ExecutionPolicy Bypass -File scripts\install.ps1`).
   - Automatically requests UAC elevation if installed under `Program Files`.
   - Auto-detects `Star Rail Game` (containing `StarRail.exe`) or prompts for the path.
   - Automatically backs up any existing legacy ReShade / `renodx-dlss5.addon64` / older `nvngx_dlssnr.dll` into `_OptiScaler_Backup_PreInstall\` so nothing conflicts and uninstall can restore them.
   - Lets you choose **Mode 1 (DX11 Stable)** or **Mode 2 (DX12 Experimental 4× MFG)**.
   - Downloads `dlss-unlocked-standalone-NR-v0.10.17.zip` from upstream GitHub into `.cache/` (or pass `-ArchivePath` to reuse a local copy).
3. Launch Honkai: Star Rail (for Mode 2, launch via `"<GameDir>\StarRail.exe" -force-d3d12`) and make sure **DLSS** is enabled in Graphics Settings.
4. Press **`Insert`** in-game to open the OptiScaler menu (`PageUp` toggles FPS overlay, `PageDown` cycles detail).
5. Run **`5_Check_Log.bat`** to verify `OptiScaler.log`.

## Utilities Included

- `1_Install.bat` — Download upstream package (if not cached), back up old DLSS5/ReShade files, deploy chosen preset, verify install.
- `2_Switch_Mode_DX11_DX12.bat` — Switch `OptiScaler.ini` between DX11 Stable (`dlss_12` + Smooth Motion 2×) and DX12 Experimental (4× MFG).
- `3_Switch_Proxy_DLL.bat` — Switch proxy DLL between `dxgi.dll`, `winmm.dll`, and `version.dll`.
- `4_Uninstall_Restore.bat` — Remove all installed OptiScaler files/folders and optionally restore backed-up pre-install files.
- `5_Check_Log.bat` — Filter `OptiScaler.log` for `dlss_12`, `SmoothMotion`, `MfgUnlock`, `DLSS-NR`, warnings, and errors.

## Credits & Upstream Projects

- [`ShyVortex/dlss-unlocked`](https://github.com/ShyVortex/dlss-unlocked) & [`ShyVortex/OptiScaler-NR-PreSR-MFG`](https://github.com/ShyVortex/OptiScaler-NR-PreSR-MFG)
- [`optiscaler/OptiScaler`](https://github.com/optiscaler/OptiScaler)
- [`wilsjo2/OptiScaler-DLSSNR-PreSR-Multipass`](https://github.com/wilsjo2/OptiScaler-DLSSNR-PreSR-Multipass)
- [`Dagherbou/OptiScaler_DLSSNR`](https://github.com/Dagherbou/OptiScaler_DLSSNR)
- [`dashdogy/RTX40MFG-Unlock`](https://github.com/dashdogy/RTX40MFG-Unlock)
