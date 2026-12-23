# VibecodeShell

A calm Quickshell desktop shell for Hyprland: a toggleable taskbar (Windows 11 style edge strip or three floating capsules) and a Nusa-style dynamic notch with pages for controls (Wi-Fi, Bluetooth, audio, brightness), now playing and calendar. Colors follow the wallpaper through matugen. Launcher stays rofi.

Target environment: Quickshell 0.3.2, Hyprland 0.57.2, single 1920x1080 display.

Status: M6 landed. The real taskbar is live at the bottom: workspaces, apps (rofi launcher plus pinned and running apps), system tray, battery and clock, in edge strip or floating capsule layout, with hidden and off states. Notch is still pending (`notch/`), and `dev/PalettePreview.qml` remains a dev harness. Not a daily shell yet. Serpantinum keeps running.

## Layout

```
shell.qml            Quickshell entry point, IPC functions
core/Settings.qml    settings singleton: load, validate, save
core/Apps.qml        desktop entry lookup, app icon and name resolution
theme/Tokens.qml     spacing, radius, type, motion tokens
theme/Theme.qml      live palette singleton, theme tokens, color math
theme/matugen-palette.json.template  matugen template for our palette roles
widgets/GlassSurface.qml  flat glass material shared by taskbar surfaces
widgets/Icon.qml          icon image, colorized for symbolic icons
widgets/PillButton.qml    hover and active pill background
widgets/Hairline.qml      1px outline divider
bar/TaskbarWindow.qml     bottom layer surface, edge and capsule layouts, states
bar/WorkspaceCluster.qml  workspace pills from Hyprland
bar/AppCluster.qml        launcher, pinned and running app icons
bar/SystemCluster.qml     tray, battery, clock and date
dev/PalettePreview.qml    dev-only swatches and contrast proof sheet
scripts/dev-shell.sh   run alongside serpantinum (bottom-only surfaces)
scripts/dev-swap.sh    stop serpantinum, run this, restart serpantinum on exit
scripts/vibe           call an IPC function: scripts/vibe status
scripts/update-palette.sh  render the palette from an image with matugen
scripts/check-contrast.py  WCAG AA check for semantic role pairs
```

Planned directories, added as each milestone lands: `notch/`. Settings live at `~/.config/vibecodeshell/settings.json` (or `$XDG_CONFIG_HOME/vibecodeshell/settings.json`), created on first start.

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

## Theme

Colors come from matugen, the same wallpaper pipeline serpantinum runs. `theme/matugen-palette.json.template` maps 31 matugen roles into `~/.cache/vibecodeshell/palette.json`; `theme/Theme.qml` reads that file with `FileView` and `watchChanges`, validates every value as `#rrggbb`, and animates role changes over 220ms. If the file is missing or malformed, it falls back to the neutral defaults in `Theme.qml` and logs why. Set `VIBECODESHELL_PALETTE=/path/palette.json` to override the path.

Matugen setup outside the repo (already applied):

- `~/.config/serpantinum-sync/matugen/quickshell-palette.json.template` is a symlink to the template in this repo.
- `~/.local/bin/serpantinum-user-templates.sh` has a `[templates.user_quickshell_palette]` entry.
- The block is patched into serpantinum's `assets/matugen/config.toml`.
- Pre-change backups: `~/.cache/vibecodeshell/backups/pre-m2/`.
- After a serpantinum upgrade, re-patch with `SERPANTINUM_INSTALL_DIR="$HOME/.local/share/serpantinum/current" ~/.local/bin/serpantinum-user-templates.sh`.

Wallpaper and matugen image changes regenerate the palette while serpantinum runs. Known limit: switching serpantinum to a static preset does not invoke matugen, so the palette keeps its last wallpaper-derived values until the next matugen run.

`Theme` property names avoid the matugen `onXxx` spelling because QML treats those as signal handlers: `text` (`on_surface`), `textMuted` (`on_surface_variant`), `primaryText` (`on_primary`), `primaryContainerText` (`on_primary_container`), and the same pattern for secondary, tertiary and error. `surface`, `surfaceContainer*`, `primary`, `secondary`, `tertiary`, `error`, `outline`, `inverseSurface` and `inversePrimary` keep their matugen names. `outlineVariant` is derived from `outline` at 50% because the preset-safe role set lacks it.

Render a palette from any image and check contrast:

```
scripts/update-palette.sh ~/Pictures/Wallpapers/foo.png dark
scripts/check-contrast.py                 # defaults to the live palette
scripts/vibe devPalettePreview true       # on-screen swatches, true|false
scripts/vibe themeStatus                  # loaded state, dark flag, current colors
```

## Taskbar

The taskbar is a single bottom layer surface (`vibeshell-taskbar`) with three live clusters:

- Workspaces: pills for workspaces 1 to max occupied (at least 5). Active workspace fills with `primary`, occupied workspaces use `text`, empty ones `textMuted`. Click focuses the workspace.
- Apps: rofi launcher button (`rofi -show drun`) followed by pinned entries from `taskbar.pinned` and running apps grouped by desktop entry. Running apps dim slightly, the focused app gets a tinted pill and a small `primary` dot. Click focuses the running window or launches the pinned entry.
- System: system tray items (click activates), battery percentage with UPower icon (low battery uses `error`), clock `HH:mm` and short date.

States come from settings: `edge` at 44px full width, `capsules` at 40px split into three pills, `hidden` with a 6px bottom hot zone and a small handle that slides the bar up on hover, `off` removes the window. Edge reserves 44px and capsules reserve 48px at the bottom via the layer exclusive zone; hidden and off reserve nothing. Input is masked to the visible surfaces so gaps between capsules click through to windows.

## Glass

The taskbar uses the locked glass recipe: `surfaceContainer` at 0.72 alpha over Hyprland blur (`size 8`, `passes 2`), 1px `outline` hairline at 28%, no shadow. Blur is allowed on the taskbar and notch namespaces only; shadow only under the notch.

Layer rules live in `~/.config/hypr/config/windowrules.lua` (outside the repo, backup kept next to it as `windowrules.lua.bak-m3-*`): `^vibeshell-taskbar$` and `^vibeshell-notch$` set `blur = true`, `ignore_alpha = 0.2`. The temporary dev capsule rule was removed once the real taskbar landed.

Verified by putting a black/white stripe pattern behind a capsule: the blur reads through the tint at 0.5, and 0.72 keeps text readable while still translucent. `scripts/check-contrast.py` also tests `on_surface` on the 0.72 glass composite over pure black and pure white backdrops.

## Settings and IPC

Settings live at `~/.config/vibecodeshell/settings.json`, outside the shell directory so live writes do not trigger a Quickshell config reload. The file is created on first start, watched for external edits, and rewritten (2-space JSON) when IPC changes it. Values are validated: unknown modes fall back to `capsules`, and invalid IPC values are ignored with a warning.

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
| `themeStatus` | | JSON of palette loaded state, dark flag and current colors |
| `devPalettePreview` | `true` \| `false` | opens the dev palette swatch panel |

Raw call without the wrapper: `qs -p ~/Projects/VibecodeShell/shell.qml ipc call vibeshell status`.

Keybind suggestions (not wired into Hyprland yet):

```
hl.bind(mainMod .. " + ALT + T", hl.dsp.exec_cmd("~/Projects/VibecodeShell/scripts/vibe taskbarCycle"))
hl.bind(mainMod .. " + ALT + N", hl.dsp.exec_cmd("~/Projects/VibecodeShell/scripts/vibe notchToggle"))
```

## Roadmap

- [x] M0 Direction and spec
- [x] M1 Skeleton, settings, IPC toggles, dev surfaces
- [x] M2 Theme pipeline (matugen palette JSON, live apply, contrast check)
- [x] M3 Glass and layer rules (blur on taskbar and notch namespaces, alpha 0.72 locked)
- [x] M4 Widget kit
- [x] M5 Taskbar shell (clusters, edge and capsule layouts, visibility states)
- [x] M6 App cluster and registry (pinned and running apps)
- [ ] M7 Notch shell and states (hover, pages, HUD, notices)
- [ ] M8 Audio controls
- [ ] M9 Wi-Fi and Bluetooth controls
- [ ] M10 Extra notch pages
- [ ] M11 Motion and layout polish
- [ ] M12 Integration and hardening
