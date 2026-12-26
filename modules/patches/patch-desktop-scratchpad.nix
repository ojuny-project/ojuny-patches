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

          save_size() {
            local client="$1"
            local width height
            width="$(printf '%s' "$client" | jq -r '(.width // 0) | floor' 2>/dev/null || printf 0)"
            height="$(printf '%s' "$client" | jq -r '(.height // 0) | floor' 2>/dev/null || printf 0)"
            case "$width" in "" | *[!0-9]*) return 0 ;; esac
            case "$height" in "" | *[!0-9]*) return 0 ;; esac
            if [ "$width" -le 0 ] || [ "$height" -le 0 ]; then
              return 0
            fi
            mkdir -p "$(dirname "$state_file")"
            printf '%s %s\n' "$width" "$height" >"$state_file.tmp"
            mv "$state_file.tmp" "$state_file"
            logline "saved size ''${width}x''${height}"
          }

          read_saved_size() {
            local width="" height=""
            if [ -r "$state_file" ]; then
              read -r width height <"$state_file" || true
            fi
            case "$width" in "" | *[!0-9]*) width="" ;; esac
            case "$height" in "" | *[!0-9]*) height="" ;; esac
            if [ -z "$width" ] || [ -z "$height" ] || [ "$width" -le 0 ] || [ "$height" -le 0 ]; then
              return 0
            fi
            printf '%s %s\n' "$width" "$height"
          }

          clients="$(mmsg get all-clients 2>/dev/null || true)"
          monitors="$(mmsg get all-monitors 2>/dev/null || true)"
          [ -n "$monitors" ] || exit 1

          current="$(printf '%s' "$monitors" |
            jq -r '[.monitors[] | select(.active == true) | .name] | first // empty' 2>/dev/null ||
            true)"
          visible="$(printf '%s' "$clients" |
            jq -c --arg appid "$appid" \
              '[.clients[] | select(.appid == $appid and .is_visible == true)] | first // empty' 2>/dev/null ||
            true)"

          if [ -n "$visible" ]; then
            visible_monitor="$(printf '%s' "$visible" | jq -r '.monitor // empty' 2>/dev/null || true)"
            save_size "$visible"
            if [ -n "$current" ] && [ "$visible_monitor" = "$current" ]; then
              logline "hide on $current"
              mmsg dispatch "toggle_named_scratchpad,$appid,none,$command" >/dev/null
              exit 0
            fi
            logline "summon from another monitor"
          else
            logline "spawn"
          fi

          mmsg dispatch "toggle_named_scratchpad,$appid,none,$command" >/dev/null

          focused="$(timeout 10 mmsg watch focusing-client 2>/dev/null |
            jq -c --unbuffered --arg appid "$appid" '
              select(.appid == $appid) |
              { id: .id, width: ((.width // 0) | floor), height: ((.height // 0) | floor) }' |
            head -n 1 || true)"
          [ -n "$focused" ] || exit 0
          id="$(printf '%s' "$focused" | jq -r '.id // empty' 2>/dev/null || true)"
          current_width="$(printf '%s' "$focused" | jq -r '.width // 0' 2>/dev/null || true)"
          current_height="$(printf '%s' "$focused" | jq -r '.height // 0' 2>/dev/null || true)"
          [ -n "$id" ] || exit 0

          saved="$(read_saved_size)"
          [ -n "$saved" ] || exit 0
          read -r saved_width saved_height <<<"$saved"
          if [ "$saved_width" = "$current_width" ] && [ "$saved_height" = "$current_height" ]; then
            exit 0
          fi

          logline "restore size ''${saved_width}x''${saved_height} on client $id"
          mmsg dispatch "resizewin,$saved_width,$saved_height" "client,$id" >/dev/null 2>&1 || true
          mmsg dispatch "centerwin" "client,$id" >/dev/null 2>&1 || true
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
