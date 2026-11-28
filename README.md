# FPS Overlay - Lightweight Game Performance Monitor - Anti-cheat safe

A lightweight, no-bloat FPS overlay for Windows. Just stats on your screen while gaming — nothing else.

![Size](https://img.shields.io/badge/size-~9MB-brightgreen) ![Platform](https://img.shields.io/badge/platform-Windows-blue) ![License](https://img.shields.io/badge/license-GNU%20GPLv3-green) ![Version](https://img.shields.io/badge/version-v1.8.0-blue)

> [!WARNING]
> **Official Distribution Only:** This GitHub repository (<https://github.com/aneeskhan47/fps-overlay>) is the **only official and authorized source** for FPS Overlay.

> ⭐ If you like FPS Overlay, please leave a star. It supports the project and keeps it growing. Thank you! ⭐

---

> [!Important]
> <details>
> <summary>Read Important Information Regarding Antivirus's False Positives</summary> 
>
> #### This happens relatively frequently with specialized system tools for some key reasons:
>
> - **LibHardwareMonitor**: The FPS Overlay makes use of the [LibHardwareMonitor](https://github.com/LibreHardwaRemonitor/LibreHardwareMonitor) library to pull hardware information like your CPU temperature and GPU usage on the fly. Since this library deals directly with hardware drivers and low level system APIs heuristic based scanners such as VirusTotal often flag this as "suspicious" or "malicious behavior" since it mimics the way certain malicious software interacts with the internal system.
> - **Overlay Injection**: Since the application needs to draw an overlay ontop of your currently open windows, such as your games, certain AV scanners misinterpret this as "code injection" which is what is often flagged by AI driven security vendors.
> - **Unsigned Binaries:** The source for the application is open-source and as the executable itself is currently unsigned with a very expensive commercial certificate, a number of smaller, more sensitive AV engines are quick to "flag it as high confidence" risk since the publisher is "unknown".
>
> The easiest way for you to verify this is to examine the source code for yourself:
>
> All the code is open source here on github repo, here you can verify how the data is handled, and here you can see how its interface with the LibHardwareMonitor library. In the worst case scenario and even if you are worried, you can even build the application yourself directly on your machine.
> </details>

> [!CAUTION]
> #### Fullscreen display modes are not supported\*
> Games require **Borderless**/**Borderless Windowed**/**Borderless Fullscreen** mode to be enabled via in-game display settings in order for the FPS Overlay to show above the game window.
>
> FPS Overlay will only work in **windowed fullscreen mode** and **windowed borderless fullscreen mode**, but will not work in true **fullscreen mode** or **exclusive fullscreen mode**. True **fullscreen mode** and **exclusive fullscreen mode** on desktop means that other computer applications cannot be displayed over the application that’s in **fullscreen mode** and **exclusive fullscreen mode**.

---

## Features

- **FPS** — Real in-game framerate via Windows **ETW** (DirectX 9–12, OpenGL, Vulkan)
- **CPU** — Usage, temperature, optional **power draw (W)**, optional **fan speed (RPM)**, and optional **clock (MHz)** with a minimal sparkline; pick the clock sensor in settings
- **GPU** — Usage, temperature, optional **power draw (W)**, and optional **fan speed (RPM)** (NVIDIA, AMD, Intel)
- **GPU core clock** — Optional **core frequency (MHz)** with a minimal sparkline; pick the clock sensor for the **selected GPU**
- **Multi-GPU** — Detect all discrete GPUs and choose which one to monitor
- **VRAM** — Memory usage (percent and used / total GB)
- **RAM** — System memory usage (percent and used / total GB)
- **Three layouts** — **Vertical** stack, **horizontal** compact one-liner, or a **Steam-style** bar
- **Temperature units** — Celsius or Fahrenheit
- **Process label** — Shows which process is used for the FPS / game name line
- **Position & opacity** — Corners or drag-to-place; opacity for the overlay
- **Persistent settings** — Saved next to the executable (`config.ini`)
- **Fully click-through** — Does not steal mouse focus from games
- **Custom hotkeys** — Toggle visibility and exit (default: **Insert** and **End**)
- **System tray** — Minimized when running in the background
- **CTRL + drag / CTRL + right-click menu** — Move the overlay or open hide / settings / exit without affecting other apps
- **Localization With RTL Support** — Supports 16 languages with RTL support for Arabic, Persian, Urdu, and other RTL languages.
- **Capture-clean by default** — Invisible to screenshots and screen recordings (Windows 10 2004+), still visible to your eyes; see [Screenshot / recording exclusion](#screenshot--recording-exclusion)
- **OLED-friendly** — Optional slow HUD drift so static numbers never burn into the same panel pixels; see [Burn-in protection](#burn-in-protection)
- **Lightweight on disk** — No installer, no background services, **~9 MB portable folder** (runtime memory ≈ 500 MB, mostly the bundled .NET runtime behind LibreHardwareMonitor — see [Footprint](#footprint))

## Screenshots

| Main Settings | Vertical layout |
|:---:|:---:|
| ![Main Settings](screenshots/main_settings.png) | ![Vertical layout](screenshots/vertical_layout.png) |

| Horizontal compact | Steam-like layout |
|:---:|:---:|
| ![Horizontal compact](screenshots/horizontal_layout.png) | ![Steam-like layout](screenshots/steamlike_layout.png) |

## Why I Built This

I wanted a simple FPS overlay. That's it. Just FPS, CPU, GPU, RAM stats on my screen while gaming. Somehow this turned into a mass-uninstall session when I realized every existing solution came with baggage:

### What I tried and why I gave up:

| Tool | Why I Ditched It |
|------|------------------|
| **Xbox Game Bar** | Uninstalled it ages ago for performance reasons, now Windows won't let me reinstall it. Classic. |
| **NVIDIA GeForce Experience / Shadowplay / NVIDIA App** | I just want an FPS counter, not a 500MB "gaming platform" that wants to optimize my games, record everything, and run 3 background services. |
| **MSI Afterburner** | Powerful, yes. But I don't need overclocking tools, fan curves, voltage controls, and hardware monitoring graphs. I just want to see my FPS. |
| **NZXT CAM** | Came with my AIO, immediately became system tray bloatware that phones home and wants to "enhance my gaming experience." |
| **Steam Overlay** | Would be fine if more than 5% of my library was on Steam. |
| **Overwolf** | Still not sure what this actually does besides slow everything down and show ads. |
| **RivaTuner** | The OG, respect. But it's 2026 and I still don't need 90% of what it offers. |
| **Fraps** | Last updated in 2013. Enough said. |

### So I built my own:

- **~9 MB on disk** — Single .exe plus bundled DLLs, no installer, no background services (runtime memory is ~500 MB because the bundled .NET runtime hosts LibreHardwareMonitor — see [Footprint](#footprint))
- **C++ with DirectX 11 + Dear ImGui** — As lightweight as it gets
- **No account required. No telemetry. No "gaming optimization" features. No social integration. No ads. Just stats.**

## Download

Grab the latest release from the [Releases](../../releases) page.

Or build it yourself [(see below)](#building-from-source).

## Usage

1. Run the *overlay.exe* (Administrator required)
   1. It will prompt you to install PawnIO if it's not already installed or update it if it's outdated.
   2. You must restart your computer after the installation or updating PawnIO for FPS Overlay to work.   
> [!NOTE]
> PawnIO is a driver that is required for LibreHardwareMonitor to work which FPS Overlay rely on to get CPU and GPU stats. It is also used by the popular tools like OpenRGB. You can learn more about PawnIO [here](https://pawnio.eu/).
2. Select which stats you want to display
3. Choose your position, layout, and hotkeys
4. Click **Start Overlay**
5. Game on!

### Controls

| Action | How |
|--------|-----|
| Move overlay | Hover over overlay + hold **CTRL** + drag |
| Right-click menu | Hover over overlay + hold **CTRL** + right-click |
| Toggle visibility | Your configured hotkey (default: **Insert**) |
| Manual hide (screenshot/recording mode) | **CTRL** + your hide hotkey (default: **CTRL + F10**) — hides the overlay *and* pauses all data collection; press again or use the tray menu to resume |
| Exit | Your configured hotkey (default: **End**) |

> **Note:** The overlay only responds to CTRL when your mouse is hovering over it, so it won't interfere with CTRL shortcuts in other applications.

### Screenshot / recording exclusion

By default the overlay keeps itself out of captures: it stays on your screen, but screenshots and
screen recordings show whatever is behind it. This uses `SetWindowDisplayAffinity` with
`WDA_EXCLUDEFROMCAPTURE`, which needs **Windows 10 version 2004 (build 19041) or newer**.
Toggle it in **Settings → Display → "Hide overlay from screenshots & recordings"**.

| Capture tool | Result |
|---|---|
| PrintScreen / Snipping Tool / most screenshot tools | HUD not in the image, no side effects |
| OBS — Display Capture (WGC or DXGI desktop duplication) | HUD silently skipped, recording works |
| OBS — Window Capture / Game Capture | HUD never included (captures the game's swapchain only) |
| NVIDIA App, Xbox Game Bar | May refuse to start recording ("a protected app is blocking capture") — turn the option off, or let the tool capture the game window only |
| Phone camera / capture card | Records the HUD normally — this only affects software capture paths |

Screen magnifiers and streaming / remote-play tools also do not see the overlay. On older Windows
builds the checkbox is greyed out; `CTRL` + the hide hotkey remains the fallback.

### Burn-in protection

On OLED panels a static overlay can burn the same glyphs into the panel over months. The setting
**Settings → Display → "Reduce OLED burn-in (slow HUD drift)"** (on by default) drifts the whole
HUD by 0–4 px horizontally and 0–3 px vertically, on two slow incommensurate cycles (64 s / 90 s) —
about 0.06 px/s, so it is imperceptible while reading, but no pixel stays lit in exactly the same
place. The drift pauses while you `CTRL`-drag the overlay. Harmless on LCD, where it can be turned off.

### Footprint

| Metric | Value |
|---|---|
| Install folder | ~9 MB (`overlay.exe` + 2 DLLs + `locales\`) |
| Working set | ≈ 500 MB |
| Private commit | ≈ 1.4 GB |
| Threads | ≈ 100 |
| CPU, overlay hidden or idle | ≈ 0.3 % of one core |
| CPU, overlay on screen | 1–2 % of one core (paced, see below) |

The memory is not the overlay itself: LibreHardwareMonitor is .NET, so `LibreHardwareMonitorLib.dll`
is hosted through the bundled CLR (`lhwm-wrapper.dll`). That is the price of reading CPU/GPU
sensors without a separate service.

### Performance notes

- **Paced rendering** — the HUD only redraws at ~30 fps while idle (sensor values update at 1 Hz);
the full display rate is used while you `CTRL`-drag, and nothing is presented while the overlay is
hidden. Without the cap a 4K/160 Hz panel would be repainted 160 times a second for a static overlay.
- **Sensor polling runs on a worker thread** — every poll crosses into .NET; doing that on the render
thread caused frame-time spikes. The renderer only publishes the sensor paths it wants.
- **Foreground detection is event-driven** — a `WinEventHook(EVENT_SYSTEM_FOREGROUND)` wakes the main
loop the moment a game comes back, instead of polling. The process name for the current foreground
window is cached, so there is no per-frame `OpenProcess`.
- **Device-loss recovery** — if the GPU driver resets (TDR) or is updated mid-session, the D3D11 device
and swapchain are rebuilt instead of freezing on the last frame.

### config.ini reference

Settings live in `config.ini` next to `overlay.exe` and are written when the overlay exits. The
interesting keys (everything else is also editable from the settings window):

| Key | Default | Meaning |
|---|---|---|
| `[Layout] excludeFromCapture` | `1` | Hide the overlay from screenshots / recordings |
| `[Layout] burnInShift` | `1` | Slow HUD drift (OLED burn-in protection) |
| `[Layout] opacity` / `textOpacity` | `85` / `100` | Background / text transparency |
| `[Layout] overlayScale` | `100` | Text & spacing scale, 50–200 % |
| `[AutoHide] autoHideOnNonGame` | `1` | Only show the overlay when a game is foreground |
| `[AutoHide] gameWhitelist` / `gameBlacklist` | empty | Comma-separated exe names (always / never treated as a game) |
| `[Hotkeys] toggleKey` / `exitKey` / `hideKey` | `Insert` / `End` / `F10` | Virtual-key codes |
| `[Hotkeys] hideKeyCtrl` | `1` | Require CTRL for the manual-hide hotkey |

If startup seems stuck after installing PawnIO, clear `[App] PawnIORequiresReboot` and the
`fpsoverlay-pawnio-reboot.state` sidecar next to the executable.

## Why ETW? Why Admin?

There are basically 3 ways to get real game FPS:

| Method | How it works | Downsides |
|--------|--------------|-----------|
| **DLL Injection** (RivaTuner/Afterburner) | Hooks directly into the game's graphics calls | Can trigger anti-cheat bans or crash games |
| **Vendor Hooks** (NVIDIA/AMD overlays) | Built into their drivers | Comes with hundreds of MB of bloatware and background services |
| **ETW** (Windows Event Tracing) | Kernel-level Windows API that fires events when any process presents a frame | Requires admin privileges |

I went with **ETW** because:

- **Anti-cheat safe** — Doesn't touch game processes at all
- **Universal** — Works with DirectX 9/10/11/12, OpenGL, and Vulkan games
- **No injection** — Nothing gets loaded into the game

The tradeoff is that ETW requires admin because it's a system-wide kernel tracing API. Windows won't let unprivileged apps listen to cross-process events for security reasons. Same reason PresentMon and CapFrameX need admin — it's a Windows security requirement, not a design choice.

### Graphics API Compatibility

| Graphics API | Supported |
|--------------|-----------|
| DirectX 12 | ✅ Yes |
| DirectX 11 | ✅ Yes |
| DirectX 10/10.1 | ✅ Yes |
| DirectX 9 | ✅ Yes (via D3D9 ETW provider) |
| OpenGL | ✅ Yes (via DxgKrnl ETW provider) |
| Vulkan | ✅ Yes (via DxgKrnl ETW provider) |

## Building from Source

### Requirements

- Windows 10/11 (screenshot exclusion needs Windows 10 2004 / build 19041 or newer)
- Visual Studio **Build Tools for VS 2026 / VS 18** — the project uses `PlatformToolset v145`.
  On a VS 2022-only machine (v143) either install the newer toolset or change `PlatformToolset`
  in `FPSOverlay.vcxproj` to `v143` (C++20, `/utf-8`, x64).

### Build

```bash
git clone https://github.com/aneeskhan47/fps-overlay.git
cd fps-overlay
build-msvc.bat
```

The output is `build\overlay\overlay.exe` along with required DLLs.

### Dependencies (included)

- [Dear ImGui](https://github.com/ocornut/imgui) — Immediate mode GUI
- [LibreHardwareMonitor](https://github.com/LibreHardwareMonitor/LibreHardwareMonitor) — Cross-vendor hardware monitoring
- [lhwm-cpp-wrapper](https://gitlab.com/OpenRGBDevelopers/lhwm-wrapper) — C++ wrapper for LibreHardwareMonitor
- [RTLScript](https://github.com/neondigital/RTLScript) — RTLScript library for RTL language support.
- DirectX 11 SDK (Windows SDK)

## Project Structure

```
fps-overlay/
├── src/
│   ├── main.cpp        # All application code
│   └── resource.rc     # Windows resources (icon, version info)
├── libs/
│   ├── imgui/          # Dear ImGui library
│   └── lhwm/           # LibreHardwareMonitor wrapper
├── build/              # Build output
│   ├── overlay/        # Release binaries (from build-msvc.bat)
│   │   ├── overlay.exe
│   │   ├── lhwm-wrapper.dll
│   │   └── LibreHardwareMonitorLib.dll
│   └── config.ini      # Settings (created on first run, next to overlay.exe)
├── icon.ico            # Application icon
├── build-msvc.bat      # Build script
├── FPSOverlay.vcxproj  # Visual Studio project
└── README.md
```

## Tech Stack

- **Language:** C++20
- **Build:** MSVC (Visual Studio Build Tools)
- **Graphics:** DirectX 11
- **UI:** Dear ImGui
- **FPS Tracking:** Windows ETW (Event Tracing for Windows) with D3D9, DXGI, and DxgKrnl providers
- **CPU Stats:** LibreHardwareMonitor 
- **GPU Stats:** LibreHardwareMonitor (supports NVIDIA, AMD, Intel)
- **Windowing:** Win32 API (layered transparent window)\

## Credits

- [aneeskhan47](https://github.com/aneeskhan47) - Creator and maintainer
- [contributors](https://github.com/aneeskhan47/fps-overlay/graphs/contributors) - Contributors
- [LibreHardwareMonitor](https://github.com/LibreHardwareMonitor/LibreHardwareMonitor) - LibreHardwareMonitor library
- [lhwm-cpp-wrapper](https://gitlab.com/OpenRGBDevelopers/lhwm-wrapper) - C++ wrapper for LibreHardwareMonitor
- [RTLScript](https://github.com/neondigital/RTLScript) - RTLScript library for RTL language support.

## Like this project?

 Please consider leaving a tip on Ko-Fi :)

 <p align="center"><a href='https://ko-fi.com/aneeskhan47' target='_blank'><img height='42' style='border:0px;height:42px;' src='https://cdn.ko-fi.com/cdn/kofi3.png?v=3' border='0' alt='Buy Me a Coffee at ko-fi.com' /></a></p>
  
*No bloat. No telemetry. Just stats.*
