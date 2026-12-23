# VibecodeShell design direction

A personal Hyprland desktop shell for one user on a 1920x1080 screen: a calm, toggleable taskbar and a Nusa-style living notch. The shell sits at the edge of attention; the desktop content is the focus.

**Dial: ENERGY 1 / RHYTHM 2 / MOTION 2**

- **ENERGY 1**: the shell is peripheral. Surfaces sit quiet and low-contrast against the wallpaper. No gradients, no glow, no decorative marks.
- **RHYTHM 2**: the taskbar has three different clusters (workspaces, apps, system), so the floating mode repeats one shape with deliberate variation. Notch pages differ in layout because their content demands it, not for decoration.
- **MOTION 2**: motion explains state changes only: notch open and close, HUD, page switch, hover and focus color. Nothing moves on a loop.

## Surfaces and glass budget

Glass is an accent, not the material of everything.

- Blur is allowed on exactly two layer surfaces: the taskbar and the notch. Each owns its namespace and a translucent tint built from the matugen surface role.
- Nothing else is blurred. Pages inside the notch use solid tint layers from the palette (`surfaceContainer` steps), not a second layer of glass.
- The notch is the only surface that casts a shadow: a soft, natural shadow under it, because it must read as a physical notch hanging off the top edge. The taskbar is flat; floating capsules rely on tint contrast and a hairline border.
- Borders: 1px hairline from `outline` at 28% alpha on floating capsules and the notch edge.
- Glass recipe (locked in M3): tint `surfaceContainer` at 0.72 alpha over Hyprland blur (`size 8`, `passes 2`, global config), with `ignore_alpha` 0.2 on the layer rule so fully transparent pixels stay unblurred. 0.72 keeps `text` at WCAG AA or better over glass even against a pure white or pure black backdrop, while still letting the blur read. The taskbar capsule dev harness proves it; `scripts/check-contrast.py` tests the worst-case composites.
- Layer rules live in `~/.config/hypr/config/windowrules.lua` (outside the repo), matched by namespace: `^vibeshell-taskbar$` and `^vibeshell-notch$`, plus temporary `^vibeshell-dev$` until M5 replaces the dev capsule.

## Color

Colors come live from matugen, the same wallpaper-derived pipeline serpantinum already runs. Components never hardcode hex values.

- Semantic roles used in the shell: `surface`, `surfaceContainerLow`, `surfaceContainerHigh`, `onSurface`, `onSurfaceVariant`, `primary`, `outlineVariant`, `error`, `scrim`. In QML they map to QML-safe names (`text`, `textMuted`, `primaryText`, ...; see README), because `onXxx` reads as a signal handler.
- `primary` is the single accent. It marks active and selected state only and never fills a large area.
- `error` and warning tones appear only for real states: failed connection, low battery, muted microphone.
- Hierarchy comes from neutral surface steps first, accent last.
- Light and dark both come from the palette and must pass WCAG AA contrast over the tinted glass.
- Status dots mark real live state only. No dot without state, no glow, no pulse.

## Typography

- UI family: **Adwaita Sans**. Reason: humanist sans already native to the desktop's app chrome, readable at small sizes, and it keeps the shell from inventing a typographic voice louder than the desktop.
- Scale in px: caption 11, body 13, title 15, display 20. Weights: regular and semibold only.
- No uppercase tracked labels, no monospace headings. Monospace appears only for genuinely tabular or technical values if needed.
- Icons: system icon theme symbols for tray and apps (app icons resolved from `.desktop` entries). No emoji.

## Shape and spacing

- Spacing base 4: 4, 8, 12, 16, 24.
- Radius roles:
  - `capsule`: fully rounded (height / 2) for taskbar capsules, the notch pill, switches and indicator fills.
  - `surface`: 20px for the expanded notch card.
  - `control`: 12px for rows, buttons and inputs inside surfaces.
  - Not everything is a pill; radius encodes hierarchy.
- Initial sizes, tuned during build: taskbar edge height 44, floating capsule height 40, capsule gap 8, floating inset 8, closed notch pill height 30.

## Motion

- Durations: fast 120ms (hover, color), base 220ms (small open and close, page switch), slow 320ms (notch expand and collapse).
- Notch expand and collapse use a gentle spring or critically damped curve, tuned on screen.
- Volume and brightness HUD expands, holds 1.2s after the last change, then collapses.
- No infinite animations, pulses, breathing, or floating. Idle means still and no CPU.

## Content and state rules

- Every value comes from a live service. No filler names, numbers, or fake events.
- Empty, loading, and error states name the cause and the next action.
- Keyboard: visible focus on every interactive element, Esc closes overlays, sliders respond to arrows.
- Both taskbar and notch can be switched off from settings and from a keybind.
