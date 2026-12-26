/*
  @menu
  displayname = "Desktop Scratchpad";
  icon = "folder-symbolic";
  order = 65;
  description = "Desktop Scratchpad workspace summoned as a Mango named scratchpad";
  category = "Patches";
  systems = [ "all" ];
*/

# @inputs name = "desktop-scratchpad"; url = "github:ojuny-project/desktop-scratchpad";

{ self, inputs, ... }:
let
  hasScratchpad = inputs ? desktop-scratchpad;
in
{
  flake.modules.nixos.patch-desktop-scratchpad =
    { config, lib, ... }:
    {
      options.ojuny.patch.desktop-scratchpad = {
        enable = lib.mkEnableOption "Desktop Scratchpad";

        modifier = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ "ALT" ];
          description = "Mango modifier keys that summon Desktop Scratchpad.";
        };

        keys = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ "grave" ];
          description = "Mango key names that summon Desktop Scratchpad.";
        };
      };

      imports = [ self.modules.nixos.scratchpad-backend ];

      config = {
        # @option widget = "switch"; label = "Desktop Scratchpad"; group = "Desktop Scratchpad"; description = "Install Desktop Scratchpad and summon it as a Mango named scratchpad.";
        ojuny.patch.desktop-scratchpad.enable = false;

        # @option widget = "list"; label = "Modifiers"; group = "Keybind"; itemLabel = "Modifier"; addLabel = "Add modifier"; visibleWhen.path = "ojuny.patch.desktop-scratchpad.enable"; visibleWhen.equals = true; description = "Mango modifier keys that summon Desktop Scratchpad.";
        ojuny.patch.desktop-scratchpad.modifier = [ "ALT" ];

        # @option widget = "list"; label = "Keys"; group = "Keybind"; itemLabel = "Key"; addLabel = "Add key"; visibleWhen.path = "ojuny.patch.desktop-scratchpad.enable"; visibleWhen.equals = true; description = "Mango key names that summon Desktop Scratchpad.";
        ojuny.patch.desktop-scratchpad.keys = [ "grave" ];
      };
    };

  flake.modules.nixos.scratchpad-backend =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.ojuny.patch.desktop-scratchpad;
      active = cfg.enable && (config.ojuny.patches or true);
      appId = "org.ojuny.DesktopScratchpad";
      scratchpadPackage =
        if hasScratchpad then
          inputs.desktop-scratchpad.packages.${pkgs.stdenv.hostPlatform.system}.default
        else
          null;
      scratchpadCommand =
        if scratchpadPackage != null then
          "${scratchpadPackage}/bin/desktop-scratchpad"
        else
          "desktop-scratchpad";

      toggle = pkgs.writeShellApplication {
        name = "ojuny-desktop-scratchpad-toggle";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.jq
        ];
        text = ''
          set -euo pipefail

          appid=${lib.escapeShellArg appId}
          command=${lib.escapeShellArg scratchpadCommand}
          state_file="''${XDG_STATE_HOME:-$HOME/.local/state}/ojuny/desktop-scratchpad/size"
          log="''${XDG_RUNTIME_DIR:-/tmp}/ojuny-desktop-scratchpad-toggle.log"

          logline() {
            printf '%s %s\n' "$(date +%H:%M:%S)" "$*" >>"$log" 2>/dev/null || true
          }

          save_geometry() {
            local client="$1"
            local width height x y monitor_name mon_x mon_y rel_x rel_y
            width="$(printf '%s' "$client" | jq -r '(.width // 0) | floor' 2>/dev/null || printf 0)"
            height="$(printf '%s' "$client" | jq -r '(.height // 0) | floor' 2>/dev/null || printf 0)"
            x="$(printf '%s' "$client" | jq -r '(.x // 0) | floor' 2>/dev/null || printf 0)"
            y="$(printf '%s' "$client" | jq -r '(.y // 0) | floor' 2>/dev/null || printf 0)"
            monitor_name="$(printf '%s' "$client" | jq -r '.monitor // empty' 2>/dev/null || true)"
            if ! [[ "$width" =~ ^[0-9]+$ ]] || ! [[ "$height" =~ ^[0-9]+$ ]]; then
              return 0
            fi
            if [ "$width" -le 0 ] || [ "$height" -le 0 ]; then
              return 0
            fi
            if [ -z "$monitor_name" ] || ! [[ "$x" =~ ^-?[0-9]+$ ]] || ! [[ "$y" =~ ^-?[0-9]+$ ]]; then
              return 0
            fi
            mon_x="$(printf '%s' "$monitors" |
              jq -r --arg name "$monitor_name" \
                '[.monitors[] | select(.name == $name)][0] | .x // empty' 2>/dev/null ||
              true)"
            mon_y="$(printf '%s' "$monitors" |
              jq -r --arg name "$monitor_name" \
                '[.monitors[] | select(.name == $name)][0] | .y // empty' 2>/dev/null ||
              true)"
            if ! [[ "$mon_x" =~ ^-?[0-9]+$ ]] || ! [[ "$mon_y" =~ ^-?[0-9]+$ ]]; then
              return 0
            fi
            rel_x=$((x - mon_x))
            rel_y=$((y - mon_y))
            mkdir -p "$(dirname "$state_file")"
            printf '%s %s %s %s\n' "$width" "$height" "$rel_x" "$rel_y" >"$state_file.tmp"
            mv "$state_file.tmp" "$state_file"
            logline "saved geometry ''${width}x''${height} at $rel_x,$rel_y"
          }

          read_saved_geometry() {
            local width="" height="" x="" y=""
            if [ -r "$state_file" ]; then
              read -r width height x y <"$state_file" || true
            fi
            if ! [[ "$width" =~ ^[0-9]+$ ]] || ! [[ "$height" =~ ^[0-9]+$ ]]; then
              return 0
            fi
            if [ "$width" -le 0 ] || [ "$height" -le 0 ]; then
              return 0
            fi
            if [[ "$x" =~ ^-?[0-9]+$ ]] && [[ "$y" =~ ^-?[0-9]+$ ]]; then
              printf '%s %s %s %s\n' "$width" "$height" "$x" "$y"
            else
              printf '%s %s\n' "$width" "$height"
            fi
          }

          clients="$(mmsg get all-clients 2>/dev/null || true)"
          monitors="$(mmsg get all-monitors 2>/dev/null || true)"
          [ -n "$monitors" ] || exit 1

          current="$(printf '%s' "$monitors" |
            jq -r '[.monitors[] | select(.active == true) | .name] | first // empty' 2>/dev/null ||
            true)"
          existing="$(printf '%s' "$clients" |
            jq -c --arg appid "$appid" \
              '[.clients[] | select(.appid == $appid)] | first // empty' 2>/dev/null ||
            true)"

          if [ -n "$existing" ]; then
            existing_monitor="$(printf '%s' "$existing" | jq -r '.monitor // empty' 2>/dev/null || true)"
            existing_visible="$(printf '%s' "$existing" | jq -r '.is_visible // false' 2>/dev/null || true)"
            save_geometry "$existing"
            if [ "$existing_visible" = "true" ] && [ -n "$current" ] && [ "$existing_monitor" = "$current" ]; then
              logline "hide on $current"
              mmsg dispatch "toggle_named_scratchpad,$appid,none,$command" >/dev/null
              exit 0
            fi
            if [ "$existing_visible" = "true" ]; then
              logline "summon from another monitor"
            else
              logline "summon hidden window"
            fi
          else
            logline "spawn"
          fi

          mmsg dispatch "toggle_named_scratchpad,$appid,none,$command" >/dev/null

          client_after="$(timeout 10 mmsg watch focusing-client 2>/dev/null |
            jq -c --unbuffered --arg appid "$appid" '
              select(.appid == $appid) |
              {
                id: .id,
                monitor: (.monitor // ""),
                x: ((.x // 0) | floor),
                y: ((.y // 0) | floor)
              }' |
            head -n 1 || true)"
          [ -n "$client_after" ] || exit 0
          id="$(printf '%s' "$client_after" | jq -r '.id // empty' 2>/dev/null || true)"
          client_monitor="$(printf '%s' "$client_after" | jq -r '.monitor // empty' 2>/dev/null || true)"
          current_x="$(printf '%s' "$client_after" | jq -r '.x // empty' 2>/dev/null || true)"
          current_y="$(printf '%s' "$client_after" | jq -r '.y // empty' 2>/dev/null || true)"
          [ -n "$id" ] || exit 0

          saved="$(read_saved_geometry)"
          [ -n "$saved" ] || exit 0
          read -r saved_width saved_height saved_x saved_y <<<"$saved"

          logline "restore size ''${saved_width}x''${saved_height} on client $id"
          mmsg dispatch "resizewin,$saved_width,$saved_height" "client,$id" >/dev/null 2>&1 || true

          [ -n "$saved_x" ] && [ -n "$saved_y" ] || exit 0
          client_monitor="''${client_monitor:-$current}"
          monitor="$(printf '%s' "$monitors" |
            jq -c --arg name "$client_monitor" \
              '[.monitors[] | select(.name == $name)][0] // empty' 2>/dev/null ||
            true)"
          [ -n "$monitor" ] || exit 0
          mon_x="$(printf '%s' "$monitor" | jq -r '.x // empty' 2>/dev/null || true)"
          mon_y="$(printf '%s' "$monitor" | jq -r '.y // empty' 2>/dev/null || true)"
          mon_width="$(printf '%s' "$monitor" | jq -r '.width // empty' 2>/dev/null || true)"
          mon_height="$(printf '%s' "$monitor" | jq -r '.height // empty' 2>/dev/null || true)"
          if ! [[ "$mon_x" =~ ^-?[0-9]+$ ]] || ! [[ "$mon_y" =~ ^-?[0-9]+$ ]] ||
            ! [[ "$mon_width" =~ ^[0-9]+$ ]] || ! [[ "$mon_height" =~ ^[0-9]+$ ]]; then
            exit 0
          fi
          target_x=$((mon_x + saved_x))
          target_y=$((mon_y + saved_y))
          max_x=$((mon_x + mon_width - saved_width))
          max_y=$((mon_y + mon_height - saved_height))
          if [ "$max_x" -lt "$mon_x" ]; then max_x=$mon_x; fi
          if [ "$max_y" -lt "$mon_y" ]; then max_y=$mon_y; fi
          if [ "$target_x" -lt "$mon_x" ]; then target_x=$mon_x; fi
          if [ "$target_y" -lt "$mon_y" ]; then target_y=$mon_y; fi
          if [ "$target_x" -gt "$max_x" ]; then target_x=$max_x; fi
          if [ "$target_y" -gt "$max_y" ]; then target_y=$max_y; fi
          if ! [[ "$current_x" =~ ^-?[0-9]+$ ]] || ! [[ "$current_y" =~ ^-?[0-9]+$ ]]; then
            exit 0
          fi
          delta_x=$((target_x - current_x))
          delta_y=$((target_y - current_y))
          if [ "$delta_x" -lt 0 ]; then
            move_x="$delta_x"
          else
            move_x="+$delta_x"
          fi
          if [ "$delta_y" -lt 0 ]; then
            move_y="$delta_y"
          else
            move_y="+$delta_y"
          fi
          logline "restore position $target_x,$target_y on monitor $client_monitor client $id"
          mmsg dispatch "movewin,$move_x,$move_y" "client,$id" >/dev/null 2>&1 || true
        '';
      };
    in
    {
      config = lib.mkIf active {
        assertions = [
          {
            assertion = hasScratchpad;
            message = "ojuny.patch.desktop-scratchpad requires inputs.desktop-scratchpad. Add github:ojuny-project/desktop-scratchpad to the host flake.";
          }
          {
            assertion = cfg.modifier != [ ] || cfg.keys != [ ];
            message = "ojuny.patch.desktop-scratchpad: the keybind needs at least one modifier or key.";
          }
        ];

        environment.systemPackages = [ toggle ] ++ lib.optional hasScratchpad scratchpadPackage;

        desktop.ojuny.mango.binds.common.ojunyDesktopScratchpad = lib.mkIf (cfg.modifier != [ ] || cfg.keys != [ ]) {
          modifier = cfg.modifier;
          keys = cfg.keys;
          dispatcher = "spawn";
          args = "${toggle}/bin/ojuny-desktop-scratchpad-toggle";
          description = "Toggle Desktop Scratchpad";
          group = "Applications";
          subcat = "Scratchpad";
        };

        desktop.ojuny.mango.rules.window_rule = lib.mkAfter [
          {
            app_id = appId;
            is_named_scratchpad = 1;
          }
        ];
      };
    };
}
