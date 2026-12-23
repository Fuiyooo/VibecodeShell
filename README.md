# VibecodeShell

A calm Quickshell desktop shell for Hyprland: a toggleable taskbar (Windows 11 style edge strip or three floating capsules) and a Nusa-style dynamic notch with pages for controls (Wi-Fi, Bluetooth, audio, brightness), now playing and calendar. Colors follow the wallpaper through matugen. Launcher stays rofi.

Target environment: Quickshell 0.3.2, Hyprland 0.57.2, single 1920x1080 display.

Status: M1 landed: settings load and save live, IPC toggles work, and a small dev capsule shows the current taskbar and notch state. Not a daily shell yet. Serpantinum keeps running.

## Layout

```
shell.qml            Quickshell entry point, IPC functions
settings.json        user settings, rewritten live by IPC
core/Settings.qml    settings singleton: load, validate, save
theme/Tokens.qml     spacing, radius, type, motion tokens
dev/StatusCapsule.qml  dev-only state capsule, removed in M5
scripts/dev-shell.sh   run alongside serpantinum (bottom-only surfaces)
scripts/dev-swap.sh    stop serpantinum, run this, restart serpantinum on exit
scripts/vibe           call an IPC function: scripts/vibe status
```

Planned directories, added as each milestone lands: `bar/`, `notch/`, `widgets/`.

## Design

Read [DESIGN.md](DESIGN.md) before touching anything visual. Dial: ENERGY 1 / RHYTHM 2 / MOTION 2.

## Run

The repo is symlinked at `~/.config/quickshell`, so plain `qs` picks it up.

```
qs -p ~/Projects/VibecodeShell/shell.qml   # run alongside the current shell
scripts/dev-shell.sh                       # same, with logs in the terminal
scripts/dev-swap.sh                        # stop serpantinum, run this, restart serpantinum on exit
```

`dev-shell.sh` leaves serpantinum running. Use it while the new shell only draws at the bottom; the top-center notch will collide with serpantinum's top bar once M7 lands. `dev-swap.sh` stops the running serpantinum session for the length of the test, so the wallpaper and notifications pause until it exits. Do not start it while you still depend on the current bar.

## Settings and IPC

`settings.json` is read on start, watched for external edits, and rewritten (2-space JSON) when IPC changes it. Values are validated: unknown modes fall back to `capsules`, and invalid IPC values are ignored with a warning.

| Key | Values | Meaning |
|---|---|---|
| `taskbar.enabled` | `true` / `false` | off removes the surface entirely |
| `taskbar.mode` | `"edge"` / `"capsules"` | Windows 11 full strip vs three floating pills |
| `taskbar.autohide` | `true` / `false` | hidden until pointer reaches the bottom edge |
| `taskbar.pinned` | array of desktop entry ids | pinned app cluster items |
| `notch.enabled` | `true` / `false` | notch on or off |
| `notch.hideInFullscreen` | `true` / `false` | step aside for fullscreen apps |
| `notch.size` | `"auto"` or number | notch scale |

Taskbar state is derived: `off` (not enabled), `hidden` (autohide on), otherwise `edge` or `capsules`. `taskbarToggle` keeps the stored mode and autohide, so toggling off and on returns to the previous look.

IPC functions, callable with `scripts/vibe <function> [args...]`:

| Function | Args | Effect |
|---|---|---|
| `status` | | JSON of effective taskbar and notch state |
| `taskbarSetMode` | `edge` \| `capsules` | sets mode, leaves enabled and autohide alone |
| `taskbarSetState` | `edge` \| `capsules` \| `hidden` \| `off` | sets the full state |
| `taskbarToggle` | | flips `enabled` |
| `taskbarCycle` | | `edge` -> `capsules` -> `hidden` -> `off` -> `edge` |
| `notchSetEnabled` | `true` \| `false` | notch on or off |
| `notchToggle` | | flips notch |

Raw call without the wrapper: `qs -p ~/Projects/VibecodeShell/shell.qml ipc call vibeshell status`.

Keybind suggestions (not wired into Hyprland yet):

```
hl.bind(mainMod .. " + ALT + T", hl.dsp.exec_cmd("~/Projects/VibecodeShell/scripts/vibe taskbarCycle"))
hl.bind(mainMod .. " + ALT + N", hl.dsp.exec_cmd("~/Projects/VibecodeShell/scripts/vibe notchToggle"))
```

## Roadmap

- [x] M0 Direction and spec
- [x] M1 Skeleton, settings, IPC toggles, dev surfaces (awaiting your on-screen check)
- [ ] M2 Theme pipeline (matugen palette JSON, live apply)
- [ ] M3 Glass and layer-shell foundation (blur layerrules, click-through)
- [ ] M4 Widget kit
- [ ] M5 Taskbar shell (clusters, edge and capsule layouts, visibility states)
- [ ] M6 App cluster and registry (pinned and running apps)
- [ ] M7 Notch shell and states (hover, pages, HUD, notices)
- [ ] M8 Audio controls
- [ ] M9 Wi-Fi and Bluetooth controls
- [ ] M10 Extra notch pages
- [ ] M11 Motion and layout polish
- [ ] M12 Integration and hardening
