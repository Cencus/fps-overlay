# AGENTS.md

Compact guidance for OpenCode sessions. Verify specifics against the code before relying on them.

## Build & run

- Canonical build: run `build-msvc.bat` from the repo root on Windows. It locates `vcvars64.bat` (tries VS 18 BuildTools first, then VS 2022 BuildTools/Community/Professional), runs `msbuild FPSOverlay.vcxproj /p:Configuration=Release /p:Platform=x64`, then copies `lhwm-wrapper.dll`, `LibreHardwareMonitorLib.dll`, and `locales\*.json` into `build\overlay\` and deletes `build\obj`.
- Output: `build\overlay\overlay.exe` + the two DLLs + a `locales\` folder. Run as **Administrator** — the linker manifest sets `UACExecutionLevel=RequireAdministrator` (ETW + LibreHardwareMonitor need it).
- `PlatformToolset` is `v145` (in `FPSOverlay.vcxproj`). Builds fail if your VS install only has `v143` — README now states this. C++20, `/utf-8`, `MultiByte` charset, `Windows` subsystem, dynamic CRT (`/MD` Release, `/MDd` Debug).
- Debug and Release share the same `OutDir` (`build\overlay\`) but different `IntDir`. Building one config after the other overwrites `overlay.exe`; the bat also wipes `build\obj` on success, so don't expect incremental obj reuse.
- No tests, lint, formatter, typecheck, or CI exist in-repo. The build is the only verification step.
- Running the binary additionally requires the PawnIO driver — see below.

## Architecture

- Single application translation unit: `src/main.cpp` (`int WINAPI WinMain`, ~5k lines). README's "all application code in main.cpp" is slightly stale — `src/locale/{locale,rtl_shape}.{cpp,h}` and vendored `libs/RTLScript`, `libs/imgui`, `libs/lhwm` are also compiled in (see the `<ItemGroup>`s in `FPSOverlay.vcxproj`).
- Locale API in `src/locale/locale.h` (namespace `locale`): `T(englishStr)`, `TF(englishFmt, ...)`, `TRaw`, `IsRtl()`, `DialogTitle/Body(id, fallback)`, `ToWide(utf8)`. **English source strings are the lookup keys**; missing translations fall back to the English identity. Catalogs are JSON at `locales/<code>.json`, loaded from `locales\` next to the exe.
- Config: `config.ini` next to `overlay.exe`, created on first run. Sections: `[Layout]` (`opacity`, `textOpacity`, `overlayScale`, `excludeFromCapture`, `burnInShift`, `customX/Y`, `position`), `[AutoHide]` (`autoHideOnNonGame`, `gameWhitelist`, `gameBlacklist`), `[Hotkeys]` (`toggleKey`/`exitKey`/`hideKey` as VK codes, `hideKeyCtrl`), `[App]` (`settingsTab`, `PawnIORequiresReboot`, `PawnIOInstallUtcHex`, `autoStart`). **Settings are only written on a graceful exit** (`SaveConfig` in the cleanup block, plus the two Reset-Position paths) — a forced kill loses unsaved changes. Constants `LAYOUT_VERTICAL/HORIZONTAL/STEAM`, `POS_*`, `SETTINGS_TAB_*` are defined near the top of `main.cpp`.
- `src/resource.rc` provides icon/version info. `PawnIO_setup.exe` (committed under `libs/lhwm/`) is embedded as a resource and extracted to `%TEMP%` at runtime. `src/resource.o` is a tracked MinGW-style leftover that the MSVC build does **not** use — don't treat it as a build output.

The manifest is `dpiAware=true` (system DPI aware), so the overlay window is created in physical pixels (e.g. 3840×2088 on a 4K/150 % display); there is no `WM_DPICHANGED` handling and the overlay is always placed on the **primary** monitor's work area.

## Render loop & background threads (performance-relevant)

Everything runs from the single `while (g_Running)` loop in `WinMain`; keep these invariants when touching it:

- **Frame pacing**: in overlay mode the loop renders at full display rate only while the user interacts (`ctrlHeld` / `g_isDragging`); otherwise a `Sleep` at the end of the overlay branch caps it at ~30 fps (sensor data only changes at 1 Hz). Hidden states never present at all.
- **`g_backendsReady`** guards every draw/shutdown path. `InitBackends()` returns `bool`; both `SwitchToOverlay()` and `SwitchToConfig()` bail out with a localized `directx_init_failed` dialog if it fails. `Present()` checks for `DXGI_ERROR_DEVICE_REMOVED/RESET` and rebuilds device + swapchain + ImGui backends via `RecreateBackends()`.
- **Sensor polling runs on `SensorWorkerThread`** (`StartSensorThread`/`StopSensorThread`). The render thread only calls `PublishSensorRequest()` (a mutex-protected copy of the `g_lhwm*Path` strings); the worker performs the `LHWM::GetSensorValue` calls and writes the plain-float display globals. Never call LHWM from the render thread.
- **Foreground detection**: `IsForegroundGame()` caches the foreground exe name per (HWND, PID) — it is called every frame. A `SetWinEventHook(EVENT_SYSTEM_FOREGROUND)` hook plus `MsgWaitForMultipleObjectsEx` replaces the old blind `Sleep(300)` poll while hidden.
- **Capture exclusion**: `ApplyCaptureExclusion()` (`WDA_EXCLUDEFROMCAPTURE`, Win10 2004+) is applied in `SwitchToOverlay()` because the overlay HWND is recreated on every mode switch. It must not fall back to `WDA_MONITOR` (black box in captures).
- **Auto-hide vs. our own window**: when `fg == g_hwnd` (the tray/right-click menu makes the overlay foreground) the loop keeps the current visibility instead of evaluating `IsForegroundGame` against itself; the menu handlers restore the previous foreground window afterwards.
- Hotkeys are polled with `GetAsyncKeyState(...) & 1` in the loop. That low bit is sticky until read (it survives while the loop isn't polling, e.g. in the settings window) — a known source of accidental manual-hide toggles.

## PawnIO driver gate (read this before running the app)

- FPS Overlay blocks startup until the **PawnIO** kernel driver is installed and the machine has rebooted since the last install/update. LibreHardwareMonitor depends on it for CPU/GPU sensors.
- Reboot-gate state is persisted in `config.ini [App]` (`PawnIORequiresReboot`, `PawnIOInstallUtcHex`) **and** a sidecar `fpsoverlay-pawnio-reboot.state` next to `overlay.exe` (some Windows locales rewrite `config.ini`, so the sidecar is the trusted backup). See `EnforcePawnIOOrExit` / `CheckPawnIORebootGateOrExit` in `main.cpp`.
- If startup is stuck after a reboot, clear both the `[App]` keys and the sidecar file.

## Locale codegen & source patchers (`tools/`)

Not part of the build. Run manually from the repo root, and only when you mean it — the patchers mutate `src/main.cpp` in place.

- `python tools/gen_ar_locale.py` — writes `locales/ar.json` from `locales/en-US.json` + a hard-coded Arabic dict; prints identity-fallbacks for missing keys.
- `python tools/gen_extra_locales.py` — writes the other non-English JSONs (fr, nl, de, it, es, pt-BR, pt-PT, ja, ko, ru, pl, tr, zh-CN, fa) from per-language dicts; reads `locales/en-US.json`.
- `python tools/patch_i18n_sidebar.py` — destructive: replaces the settings UI block in `main.cpp` (anchored at `// ── Title ──` .. `Present(0.08f, 0.08f, 0.10f, 1);`) with a sidebar layout, and wraps many `ImGui::TextColored` / `AppendMenu` calls with `locale::T()`/`TF()` and `OvCol(...)` helpers. Idempotent only while the anchors still exist; re-running after they're gone raises `SystemExit`.
- `python tools/patch_rtl_titles.py` — regex-rewrites `ImGui::TextColored(ImVec4(.55f,.70f,.95f,1), "%s", locale::T("…"))` → `RtlSectionTitle(locale::T("…"))` and the muted `.45f,.45f,.50f` variant → `RtlMutedText(...)`, writing back with `\n` newlines.

When adding a translatable string: put the English source in `main.cpp`, then either add it to the per-language dict in `tools/gen_*.py` (and re-run the generator) or rely on English identity-fallback. RTL locales need `rtl: true` in their JSON `meta`. Strings added after v1.8.0 (screenshot exclusion, burn-in drift, the `config.ini` reference section) currently exist **only** in English and rely on that fallback.

## RTL

- `libs/RTLScript` is compiled with `RTL_SCRIPT_ENABLE_FARSI`, `RTL_SCRIPT_ENABLE_HEBREW` (+ RAII variants) — these defines are set in the vcxproj for both Debug and Release.
- `src/locale/rtl_shape.{cpp,h}` plus `RtlSectionTitle` / `RtlMutedText` / `RtlRadioButton` helpers handle shaping and mirrored layout; `locale::IsRtl()` flips the settings sidebar side.

## Vendored binaries

- `libs/lhwm/` ships prebuilt `lhwm-cpp-wrapper.{lib,h}`, `lhwm-wrapper.dll`, `LibreHardwareMonitorLib.dll`, `mscoree.lib`, and the `PawnIO_setup.exe` resource. The global `.gitignore` blocks `*.dll`/`*.exe`, but `!libs/lhwm/*.dll` and `!libs/lhwm/*.exe` re-include these — don't purge that folder. `LibreHardwareMonitorLib.dll.old` is also tracked (stale backup).
