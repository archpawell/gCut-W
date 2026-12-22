# gCut-W — Windows x64 + NVIDIA Non-Destructive Video Montage Web App

A lightweight, local-first video montage web application built specifically for **Windows x64** with **NVIDIA GPU acceleration** (`NVENC`, `CUDA`, and `Vulkan`), powered by a **zero-dependency Python 3 standard-library backend** (`server.py`, no Node.js, `npm`, or `pip` required), Vanilla JS (Google Material 3 aesthetic), and local **FFmpeg / FFprobe** binaries.

> **Feature Parity:** `gCut-W v1.8.0` matches `gCut v1.8.0` (macOS) feature-for-feature, including Text & Titles (`TXT` track with 5 templates, 14 animations, Above/Under FX ordering, and bundled/custom fonts), AI Morph Bridge & Upscale/Sharpen, Tier 1 Transitions & Video FX, Master Audio Studio, Beat Detection & MagSnap, 48 fps smooth interpolation, and 5-minute chunked cached MP4 exports.

## Prerequisites (Windows x64)

1. **Python 3.9+** (standard CPython Windows x64 installer or `winget install Python.Python.3.11`; zero third-party packages needed).
   - `start.bat` automatically skips broken Microsoft Store `python.exe` stub aliases and selects a verified Python 3.9+ interpreter (`py -3`, `python`, or standard install paths).
2. **FFmpeg & FFprobe (Windows x64)**:
   ```powershell
   winget install Gyan.FFmpeg
   ```
   - Or download a static Windows x64 build from **https://www.gyan.dev/ffmpeg/builds/** (`ffmpeg-release-essentials.zip` or `full_build`) and register it inside **Tools Setup**.
   - On startup, `gCut-W` automatically checks `local_tools\bin`, `C:\ffmpeg\bin`, `C:\Program Files\ffmpeg\bin`, WinGet Links, and your system `PATH`, and probes **`h264_nvenc` / `hevc_nvenc`** hardware encoding on NVIDIA GPUs (with automatic fallback to `libx264` / `libx265`).
3. **Optional NVIDIA & AI Acceleration**:
   - **NVENC exports & 48 fps cache:** Enabled automatically when `ffmpeg` and an NVIDIA driver support `h264_nvenc` / `hevc_nvenc`.
   - **Demucs CUDA stems:** Auto-detects `nvidia-smi` and runs `-d cuda` when CUDA PyTorch is installed in `local_tools\venv` (with automatic CPU fallback).
   - **RIFE AI & Real-ESRGAN (Vulkan):** Place `rife-ncnn-vulkan.exe` / `realesrgan-ncnn-vulkan.exe` + model folders in `local_tools\bin\` or use **Tools Setup → PowerShell Script Generator**.

## Quick Launch

Double-click **`start.bat`** in Windows Explorer (or run `.\start.bat` in PowerShell / Command Prompt):
- Cleanly stops any previous `gCut-W` server listening on `localhost:3456`.
- Launches the zero-dependency `server.py` backend with a verified Python 3.9+ interpreter.
- Opens `http://localhost:3456` automatically in your default browser (binds both IPv4 `127.0.0.1` and IPv6 `[::1]` loopback for instant startup on Windows 11).
- Writes detailed startup and runtime diagnostics to **`gCut-w.log`** right inside the `gCut-W` folder for troubleshooting.

## Isolated Multi-Project Workspace

All projects are stored in `%USERPROFILE%\Documents\MontageStudio\projects\<project_id>\` (shared format with macOS `gCut`):
- `project.json` — Non-destructive 24 fps timeline metadata (`VID`, `A0`, `A1–A3`, `FX`, `TXT`, transitions, color grading, volume, fades, AI Morph settings).
- `sources/` — Media imported from Explorer, extracted `.m4a` tracks, and ZIP-imported assets (project duplication uses zero-copy **NTFS hardlinks** on the same drive with automatic copy fallback across drives).
- `cache/` — Thumbnails, 800-sample waveform peaks, 48 fps caches, AI Morph bridges, baked text overlays, and 5-minute export chunks.
- `exports/` — Rendered MP4 deliverables (720p / 1080p / 2K / 4K, H.264 / H.265, 24 fps / 48 fps, 48 kHz stereo AAC).

See **[USER_MANUAL.md](./USER_MANUAL.md)** for Windows x64 setup details, PowerShell tool installation, and the editing workflow guide.
