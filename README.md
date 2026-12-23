# VibecodeShell

A calm Quickshell desktop shell for Hyprland: a toggleable taskbar (Windows 11 style edge strip or three floating capsules) and a Nusa-style dynamic notch with pages for controls (Wi-Fi, Bluetooth, audio, brightness), now playing and calendar. Colors follow the wallpaper through matugen. Launcher stays rofi.

Target environment: Quickshell 0.3.2, Hyprland 0.57.2, single 1920x1080 display.

Status: early scaffold. Not usable as a daily shell yet. Serpantinum keeps running until this one is stable.

## Layout

```
shell.qml            Quickshell entry point
settings.json        user settings (schema below)
theme/Tokens.qml     spacing, radius, type, motion tokens
theme/qmldir         singleton registration
scripts/dev-swap.sh  run VibecodeShell in place of serpantinum, restore on exit
DESIGN.md            visual direction and rules
```

Planned directories, added as each milestone lands: `core/`, `bar/`, `notch/`, `widgets/`.

## Design

Read [DESIGN.md](DESIGN.md) before touching anything visual. Dial: ENERGY 1 / RHYTHM 2 / MOTION 2.

## Run

The repo is symlinked at `~/.config/quickshell`, so plain `qs` picks it up.

```
qs -p ~/Projects/VibecodeShell/shell.qml   # run alongside the current shell
scripts/dev-swap.sh                        # stop serpantinum, run this, restart serpantinum on exit
```

`dev-swap.sh` stops the running serpantinum session for the length of the test. Do not start it while you still depend on the current bar.

## Settings

`settings.json` holds defaults; IPC commands will edit the live state once `core/` lands.

| Key | Values | Meaning |
|---|---|---|
| `taskbar.enabled` | `true` / `false` | off removes the surface entirely |
| `taskbar.mode` | `"edge"` / `"capsules"` | Windows 11 full strip vs three floating pills |
| `taskbar.autohide` | `true` / `false` | hidden until pointer reaches the bottom edge |
| `taskbar.pinned` | array of desktop entry ids | pinned app cluster items |
| `notch.enabled` | `true` / `false` | notch on or off |
| `notch.hideInFullscreen` | `true` / `false` | step aside for fullscreen apps |
| `notch.size` | `"auto"` or number | notch scale |

## Roadmap

- [x] M0 Direction and spec
- [ ] M1 Skeleton, dev swap, toggles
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
