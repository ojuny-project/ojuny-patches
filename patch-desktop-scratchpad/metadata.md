name: Desktop Scratchpad
id: patch-desktop-scratchpad
tags: desktop, system
description: Installs Desktop Scratchpad from the desktop-scratchpad flake input and binds it as a Mango named scratchpad with configurable modifiers and keys defaulting to ALT+grave, remembering the window size and monitor-bound position across hide and summon.
dependencies:
inputs: desktop-scratchpad
version: 1

# Desktop Scratchpad

Installs Desktop Scratchpad and registers it as a Mango named scratchpad. The
default keybind is `ALT+grave`, and the window keeps its last size and
monitor-relative position when toggled, summoned from another monitor, or
launched again.

## Install and enable

```sh
ojuny-patches sync
ojuny-patches install patch-desktop-scratchpad
```

Then enable Desktop Scratchpad on the Patches page. `ojuny-patches install`
stages the module with `git add`; if you add it by hand, use the settings GUI
Sync button or `git add modules/patches/patch-desktop-scratchpad.nix` before
rebuilding.

The patch declares its flake input with:

```nix
# @inputs name = "desktop-scratchpad"; url = "github:ojuny-project/desktop-scratchpad";
```

Add it through the Flake Inputs page. The patch reports an evaluation error
when the input is missing.

## Keybind and window rule

The patch adds one Mango bind and one window rule named by the app id
`org.ojuny.DesktopScratchpad`. The default binding is `ALT+grave`; both the
modifier list and key list are editable on the patch page. The rule marks the
app as a named scratchpad so Mango keeps it floating and toggles visibility.

## Remembered size and position

The bind launches `ojuny-desktop-scratchpad-toggle`. When a visible client with
the app id is open, the script saves its size and offset from its monitor's
top-left corner to `$XDG_RUNTIME_DIR/ojuny-desktop-scratchpad-geometry`
(falling back to `/tmp`) and hides it with `minimized`. When the client is
closed, the script calls `toggle_named_scratchpad` and waits for the app id
client through `watch focusing-client`. It then restores the saved size with
`resizewin` and moves the window to the saved monitor-bound offset on the
client's current monitor with `movewin`, clamping the position to the monitor
bounds. `movewin` coordinates are sent unsigned so Mango treats them as
absolute positions, and the offset travels with the scratchpad across monitors.
The saved geometry uses four fields: relative x, relative y, width, and height.

## Removal

1. Turn Desktop Scratchpad off and rebuild.
2. Run `ojuny-patches remove patch-desktop-scratchpad`.
3. Remove the `desktop-scratchpad` input if no other patch uses it.
4. Rebuild again.
