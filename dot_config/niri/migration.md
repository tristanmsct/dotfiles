# Migration to Niri

## Guardrails

- [ ] Keep existing Hyprland config working and unchanged; build Niri config separately
- [ ] Inventory startup apps and scripts; mark each compositor-specific or reusable

## Niri configuration

- [ ] Port outputs, input, keybinds, workspaces, layouts, and animations from Hyprland config
- [ ] Port window rules, floating behavior, and decorations
- [ ] Port startup apps, environment variables, and portal settings
- [ ] Recreate scratchpads and other custom Lua behavior where needed
- [ ] Test monitors, docking, sleep/resume, and common workflows

## Shared tools and scripts

### Idle and locking

- [ ] Replace `hypridle` with compositor-independent idle manager, likely `swayidle`
- [ ] Port current 9/10/11/30-minute dim, lock, display-off, and suspend actions
- [ ] Use shared locker command; choose whether to keep separate lockers or move to `swaylock`
- [ ] Replace Hyprland-only display power commands with Niri equivalents
- [ ] Verify lock, resume brightness, keyboard backlight, suspend, and idle inhibition

### Logout

- [ ] Keep `wlogout` if it works well in Niri
- [ ] Add compositor-aware logout wrapper (`hyprctl` vs `niri msg action`)
- [ ] Check whether existing Hyprland layer rules or animations need Niri-specific handling

### Blue light filter

- [ ] Check whether `hyprsunset` works outside Hyprland; replace if not
- [ ] Evaluate `wlsunset` or `gammastep` against Niri support
- [ ] Route enable/disable scripts through one shared wrapper; test startup and hotkeys

### Compatibility and validation

- [ ] Keep compositor-specific commands in small Hyprland/Niri adapters; share the rest
- [ ] Detect active compositor reliably instead of assuming one session
- [ ] Test shared scripts in both sessions; confirm Hyprland behavior remains unchanged
