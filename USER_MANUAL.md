# gCut-W — Windows x64 + NVIDIA User Manual

**Applies to:** `gCut-W v1.8.0` (Windows 10/11 x64, NVIDIA NVENC / CUDA / Vulkan)

This guide covers installing and verifying prerequisites on **Windows x64**, launching `gCut-W` with **`start.bat`**, enabling **NVIDIA GPU acceleration**, and using the core editing, AI, and mastering workflows.

---

## 1. Requirements & Architecture

- **OS:** Windows 10 or Windows 11 (**x64 / AMD64 only**; 32-bit and Windows ARM64 are not targeted).
- **Python:** Python **3.9 or newer** (zero third-party pip packages required for `server.py`).
- **FFmpeg & FFprobe:** Windows x64 static or WinGet build (`ffmpeg.exe`, `ffprobe.exe`).
- **Optional GPU:** NVIDIA GeForce / RTX GPU with up-to-date Game Ready or Studio drivers for:
  - `h264_nvenc` / `hevc_nvenc` hardware video encoding
  - `CUDA` stem separation in Demucs (`-d cuda`)
  - `Vulkan` frame interpolation (`rife-ncnn-vulkan.exe`) and AI upscaling (`realesrgan-ncnn-vulkan.exe`)

---

## 2. Installing Python 3.11 & FFmpeg on Windows x64

### Python 3 (if not already installed)

```powershell
winget install Python.Python.3.11
```

Or download the **Windows installer (64-bit)** from https://www.python.org/downloads/ and check **Add Python to PATH**.

> **Note:** Windows includes a placeholder `python.exe` stub under `%LOCALAPPDATA%\Microsoft\WindowsApps\` that opens the Microsoft Store. `start.bat` tests every candidate interpreter and automatically skips Store stubs, preferring `py -3`.

### FFmpeg & FFprobe

Option A — **WinGet (Fastest):**
```powershell
winget install Gyan.FFmpeg
```

Option B — **Manual Static Build:**
1. Download `ffmpeg-release-essentials.zip` (or a `full_build` archive) from https://www.gyan.dev/ffmpeg/builds/.
2. Extract `ffmpeg.exe` and `ffprobe.exe` into `C:\ffmpeg\bin\` **or** directly into `gCut-W\local_tools\bin\`.
3. Alternatively, open `gCut-W` → **Tools Setup** and drop the downloaded `.zip` archive onto the **FFmpeg Binary** slot (`ffprobe.exe` is auto-registered from the same archive).

### Verify NVIDIA NVENC

```powershell
nvidia-smi
ffmpeg -hide_banner -loglevel error -f lavfi -i color=c=black:s=256x256:r=24:d=0.1 -c:v h264_nvenc -preset p4 -pix_fmt yuv420p -f null -
```

> **Note:** NVENC rejects tiny probe frames (such as `64×64` or `128×128`). `gCut-W` automatically probes at `256×256` on startup.

---

## 3. Launching `gCut-W`

Double-click **`start.bat`** inside the `gCut-W` folder (or run `.\start.bat` from PowerShell / Command Prompt).

- Stops any stale server instance on port `3456` (configurable via `PORT` environment variable).
- Prepends `local_tools\bin` and `bin` to `PATH`.
- Starts `server.py` with a verified Python 3.9+ interpreter.
- Opens `http://localhost:3456` automatically once both IPv4 (`127.0.0.1`) and IPv6 (`[::1]`) loopback listeners are bound (set `GCUT_NO_OPEN=1` to run headless).
- Writes launcher steps, Python detection, NVENC probe results, and runtime errors to **`gCut-w.log`** inside the `gCut-W` source folder.

---

## 4. Projects Workspace & Drive Navigation

- Projects are stored under `%USERPROFILE%\Documents\MontageStudio\projects\<project_id>\` (compatible with macOS `gCut` Project ZIP import/export).
- **Duplicate Project:** Uses zero-copy **NTFS hardlinks** when cloning on the same volume (automatically falling back to `shutil.copy2` across drives/exFAT).
- **Add from Disk / Relocate:** Use the **`This PC`** shortcut (or click `..` at the top of any drive like `C:\`) to browse across `C:\`, `D:\`, `E:\`, external drives, `Downloads`, `Desktop`, `Documents`, and `Videos`.
- **Cross-OS Project Sharing:** Use **Export → Project ZIP** in Projects Hub to bundle `project.json`, `cache/`, and assets cleanly. Directly copying raw project folders between macOS and Windows requires relinking externally referenced media paths.
- **File Locking Safety:** Windows prevents deleting media while a player holds an open handle. `gCut-W` pauses/clears browser media elements before deletion and retries transient file locks automatically.

---

## 5. Core Features (v1.8.0 Parity)

- **Timeline Tracks:** `TXT` (Text & Titles), `FX` (15 video filters with 0–100% intensity), `VID` (magnetic sequential video track with junction transitions), `A0` (linked video audio), and `A1–A3` (free audio tracks with mute, waveforms, beat detection, and MagSnap).
- **Text & Titles (`TXT`):** 5 templates (`Act / Chapter Center`, `Lower Third`, `Scrolling Final Credits`, `End Card`, `Custom`), 14 animations (including kinetic `Typewriter` and `Tracking Expand`), per-clip **Above FX / Under FX** layer ordering, 6 bundled offline Latin-only fonts, and custom `.ttf`/`.otf`/`.woff2`/`.woff` upload stored in `%USERPROFILE%\Documents\MontageStudio\fonts\`.
- **AI Morph Bridge & Upscale/Sharpen:** Seam frame synthesis via `rife-ncnn-vulkan.exe` (with FFmpeg `minterpolate` fallback), optional `realesrgan-ncnn-vulkan.exe` 1×/2× enhancement (with FFmpeg Lanczos + CAS fallback), and 1-click **Make Separate Segment**.
- **Export Engine:** 720p / 1080p / 2K / 4K, H.264 / H.265 (`hvc1`), 24 fps or 48 fps, **NVIDIA NVENC** (`-preset p5 -tune hq -rc vbr -cq`) or software `libx264` / `libx265`, bitrate/CQ/preset modes, 5-minute cached chunked rendering, active cancellation (terminates full Windows child process tree via `taskkill /T /F`), and Export History.
- **Tools Setup (PowerShell Auto-Installer):** Generates a Windows PowerShell script (`install_gcut_w_tools.ps1`) to set up FFmpeg/FFprobe, an isolated Python 3.11 venv with PyTorch **CUDA 12.1** (when `nvidia-smi` is detected) or CPU for Demucs, Matchering CLI, RIFE/Real-ESRGAN Vulkan executables, and VST3 plugin folders (`C:\Program Files\Common Files\VST3`).
- **One-Click GitHub Update:** Uses pure Python + `git` (no Bash required) and restarts via a detached Windows helper script logging to `%TEMP%\gcut_w_update.log`.

---

## 6. Keyboard Shortcuts

| Action | Shortcut |
|---|---|
| Play / Pause | `Space` |
| Undo / Redo | `Ctrl+Z` / `Ctrl+Shift+Z` |
| Split at Playhead | `S` |
| Trim Left / Trim Right | `[` / `]` |
| Step 1 Frame | `←` / `→` |
| Playhead-Centered Zoom | `Ctrl + Mouse Wheel` |
| Delete Selected Clip | `Delete` / `Backspace` |

---

## 7. Multi-GPU & Environment Variables

| Variable | Purpose |
|---|---|
| `PORT` | Server port (default: `3456`) |
| `GCUT_NO_OPEN=1` | Skip auto-opening the browser on launch |
| `GCUT_PROJECTS_ROOT` | Override the projects directory path |
| `GCUT_LOCAL_TOOLS_DIR` | Override `local_tools\` location |
| `GCUT_VULKAN_GPU_ID` | Force a specific Vulkan GPU index (e.g., `0` or `1`) for RIFE & Real-ESRGAN |
| `GCUT_RIFE_PATH` / `GCUT_RIFE_MODEL_DIR` | Override `rife-ncnn-vulkan.exe` binary/model paths |
| `GCUT_REALESRGAN_PATH` / `GCUT_REALESRGAN_MODEL_DIR` | Override `realesrgan-ncnn-vulkan.exe` binary/model paths |
