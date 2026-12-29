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
      options = {
        ojuny.patch.desktop-scratchpad.enable = lib.mkEnableOption "Desktop Scratchpad";
      };

      imports = [ self.modules.nixos.desktop-scratchpad-backend ];

      config = {
        # @option widget = "switch"; label = "Desktop Scratchpad"; group = "Desktop Scratchpad"; description = "Install Desktop Scratchpad and summon it as a Mango named scratchpad.";
        ojuny.patch.desktop-scratchpad.enable = false;
      };
    };

  flake.modules.nixos.desktop-scratchpad-backend =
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
          state_file="''${XDG_RUNTIME_DIR:-/tmp}/ojuny-desktop-scratchpad-geometry"
          log="''${XDG_RUNTIME_DIR:-/tmp}/ojuny-desktop-scratchpad-toggle.log"

          logline() {
            printf '%s %s\n' "$(date +%H:%M:%S)" "$*" >>"$log" 2>/dev/null || true
          }

          clients="$(mmsg get all-clients 2>/dev/null || true)"
          monitors="$(mmsg get all-monitors 2>/dev/null || true)"
          [ -n "$monitors" ] || exit 1

          visible_client="$(printf '%s' "$clients" | jq -c --arg appid "$appid" --argjson monitors "$monitors" '
            [.clients[] | select(.appid == $appid and .is_visible == true)] as $list |
            $list[0] as $client |
            select($client != null) |
            ($monitors.monitors[] | select(.name == $client.monitor)) as $mon |
            {
              id: $client.id,
              x: (($client.x - $mon.x) | floor),
              y: (($client.y - $mon.y) | floor),
              width: (($client.width // 0) | floor),
              height: (($client.height // 0) | floor)
            }' 2>/dev/null | head -n 1 || true)"

          if [ -n "$visible_client" ]; then
            id="$(printf '%s' "$visible_client" | jq -r '.id')"
            geometry="$(printf '%s' "$visible_client" | jq -r '"\(.x) \(.y) \(.width) \(.height)"')"
            read -r rel_x rel_y width height <<<"$geometry"
            if [ "$width" -gt 0 ] && [ "$height" -gt 0 ]; then
              printf '%s %s %s %s\n' "$rel_x" "$rel_y" "$width" "$height" >"$state_file"
            fi
            logline "hide client $id"
            mmsg dispatch "minimized" "client,$id" >/dev/null
            exit 0
          fi

          logline "summon"
          mmsg dispatch "toggle_named_scratchpad,$appid,none,$command" >/dev/null

          client_info="$(timeout 10 mmsg watch focusing-client 2>/dev/null |
            jq -r --unbuffered --arg appid "$appid" '
              select(.appid == $appid) | "\(.id) \(.monitor // "")"' |
            head -n 1 || true)"
          [ -n "$client_info" ] || exit 0
          read -r id client_monitor <<<"$client_info"
          [ -n "''${id:-}" ] && [ -n "''${client_monitor:-}" ] || exit 0
          [ -r "$state_file" ] || exit 0
          read -r saved_x saved_y saved_width saved_height <"$state_file" || true

          if ! [[ "''${saved_x:-}" =~ ^-?[0-9]+$ ]] ||
            ! [[ "''${saved_y:-}" =~ ^-?[0-9]+$ ]] ||
            ! [[ "''${saved_width:-}" =~ ^[0-9]+$ ]] ||
            ! [[ "''${saved_height:-}" =~ ^[0-9]+$ ]]; then
            exit 0
          fi
          if [ "$saved_width" -le 0 ] || [ "$saved_height" -le 0 ]; then
            exit 0
          fi

          monitor_info="$(printf '%s' "$monitors" | jq -r --arg name "$client_monitor" '
            (.monitors[] | select(.name == $name)) as $mon |
            "\($mon.x) \($mon.y) \($mon.width) \($mon.height)"' 2>/dev/null |
            head -n 1 || true)"
          [ -n "$monitor_info" ] || exit 0
          read -r mon_x mon_y mon_width mon_height <<<"$monitor_info"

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

          logline "restore size ''${saved_width}x''${saved_height} at $target_x,$target_y on $client_monitor"
          mmsg dispatch "resizewin,$saved_width,$saved_height" "client,$id" >/dev/null 2>&1 || true
          mmsg dispatch "movewin,$target_x,$target_y" "client,$id" >/dev/null 2>&1 || true
        '';
      };
    in
    {
      options = {
        ojuny.patch.desktop-scratchpad = {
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
      };

      config = {
        # @option widget = "list"; label = "Modifiers"; group = "Keybind"; itemLabel = "Modifier"; addLabel = "Add modifier"; visibleWhen.path = "ojuny.patch.desktop-scratchpad.enable"; visibleWhen.equals = true; description = "Mango modifier keys that summon Desktop Scratchpad.";
        ojuny.patch.desktop-scratchpad.modifier = [ "ALT" ];

        # @option widget = "list"; label = "Keys"; group = "Keybind"; itemLabel = "Key"; addLabel = "Add key"; visibleWhen.path = "ojuny.patch.desktop-scratchpad.enable"; visibleWhen.equals = true; description = "Mango key names that summon Desktop Scratchpad.";
        ojuny.patch.desktop-scratchpad.keys = [ "grave" ];

        assertions = lib.mkIf active [
          {
            assertion = hasScratchpad;
            message = "ojuny.patch.desktop-scratchpad requires inputs.desktop-scratchpad. Add github:ojuny-project/desktop-scratchpad to the host flake.";
          }
          {
            assertion = cfg.modifier != [ ] || cfg.keys != [ ];
            message = "ojuny.patch.desktop-scratchpad: the keybind needs at least one modifier or key.";
          }
        ];

        environment.systemPackages = lib.mkIf active (
          [ toggle ] ++ lib.optional hasScratchpad scratchpadPackage
        );

        desktop.ojuny.mango.binds.common.ojunyDesktopScratchpad = lib.mkIf active (
          lib.mkIf (cfg.modifier != [ ] || cfg.keys != [ ]) {
            modifier = cfg.modifier;
            keys = cfg.keys;
            dispatcher = "spawn";
            args = "${toggle}/bin/ojuny-desktop-scratchpad-toggle";
            description = "Toggle Desktop Scratchpad";
            group = "Applications";
            subcat = "Scratchpad";
          }
        );

        desktop.ojuny.mango.rules.window_rule = lib.mkIf active (
          lib.mkAfter [
            {
              app_id = appId;
              is_named_scratchpad = 1;
            }
          ]
        );
      };
    };
}
