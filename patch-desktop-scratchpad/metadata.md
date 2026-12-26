name: Desktop Scratchpad
id: patch-desktop-scratchpad
description: Installs Desktop Scratchpad from the desktop-scratchpad flake input and binds it as a Mango named scratchpad with configurable modifiers and keys defaulting to ALT+grave, remembering the window size and monitor-relative position across hide, summon and relaunch.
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

The bind launches `ojuny-desktop-scratchpad-toggle`. The script follows the quake
scratchpad flow: it queries `mmsg` clients and monitors, saves the visible or
hidden window size and offset from its monitor's top-left corner before toggling,
calls `toggle_named_scratchpad`, waits for the focused client through
`watch focusing-client`, and always restores the saved size with `resizewin` and the
saved monitor-relative position with `movewin`. The geometry is stored under
`$XDG_STATE_HOME/ojuny/desktop-scratchpad/size` (default
`~/.local/state/ojuny/desktop-scratchpad/size`) as width, height, and
monitor-relative x and y, so it survives app and session restarts. Restored
positions are clamped to the target monitor when the saved offset would place
the window outside it. Position restoration sends signed relative deltas to
`movewin` so monitors positioned at negative layout coordinates are not parsed
as relative decrements. An older two-field state file restores size only until a
window geometry is captured from a running client or the next hide.

## Removal

1. Turn Desktop Scratchpad off and rebuild.
2. Run `ojuny-patches remove patch-desktop-scratchpad`.
3. Remove the `desktop-scratchpad` input if no other patch uses it.
4. Rebuild again.
