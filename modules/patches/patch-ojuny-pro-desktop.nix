/*
  @menu
  displayname = "Ojuny Pro Desktop";
  icon = "preferences-desktop-symbolic";
  order = 166;
  description = "GNOME desktop from ojuny-pro-desktop alongside the normal Ojuny desktop";
  category = "Patches";
  systems = [ "all" ];
*/

# @inputs name = "ojuny-pro-desktop"; url = "github:ojuny-project/ojuny-pro-desktop";

{ self, inputs, ... }:
let
  hasProDesktop = inputs ? ojuny-pro-desktop;
  proDesktopModule =
    if hasProDesktop then inputs.ojuny-pro-desktop.nixosModules.default else { };
in
{
  flake.modules.nixos.patch-ojuny-pro-desktop =
    { config, lib, ... }:
    {
      options = {
        ojuny.patch.ojuny-pro-desktop.enable = lib.mkEnableOption "the Ojuny Pro GNOME desktop";
      };

      imports = [
        self.modules.nixos.ojuny-pro-desktop-backend
        self.modules.nixos.ojuny-pro-desktop-apply
      ];

      config = {
        # @option widget = "switch"; label = "Ojuny Pro Desktop"; group = "Patches"; description = "Install the GNOME Ojuny Pro desktop next to the normal Ojuny session. Keeps the existing display manager and default session.";
        ojuny.patch.ojuny-pro-desktop.enable = false;
      };
    };

  flake.modules.nixos.ojuny-pro-desktop-backend =
    { config, lib, ... }:
    let
      cfg = config.ojuny.patch.ojuny-pro-desktop;
    in
    {
      imports = [ proDesktopModule ];

      options = {
        ojuny.patch.ojuny-pro-desktop = {
          preset = lib.mkOption {
            type = lib.types.enum [
              "default"
              "windows-like"
              "macos-like"
            ];
            default = "default";
            description = "GNOME layout preset for the Ojuny Pro session.";
          };

          wallpaper = lib.mkOption {
            type = lib.types.enum [
              "default"
              "floyd"
              "stripes"
              "waves"
              "abstract"
              "retro"
              "logo"
              "city"
            ];
            default = "default";
            description = "Bundled wallpaper preset for the Ojuny Pro session.";
          };

          stylix = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Enable Stylix theming for the Ojuny Pro session.";
          };
        };
      };

      config = {
        # @option widget = "dropdown"; label = "Layout preset"; group = "Desktop"; choices = [ "default" "windows-like" "macos-like" ]; visibleWhen.path = "ojuny.patch.ojuny-pro-desktop.enable"; visibleWhen.equals = true; description = "GNOME layout preset for the Ojuny Pro session.";
        ojuny.patch.ojuny-pro-desktop.preset = "default";

        # @option widget = "dropdown"; label = "Wallpaper"; group = "Desktop"; choices = [ "default" "floyd" "stripes" "waves" "abstract" "retro" "logo" "city" ]; visibleWhen.path = "ojuny.patch.ojuny-pro-desktop.enable"; visibleWhen.equals = true; description = "Bundled wallpaper preset for the Ojuny Pro session. Recolored with the active theme palette.";
        ojuny.patch.ojuny-pro-desktop.wallpaper = "default";

        # @option widget = "switch"; label = "Stylix theming"; group = "Desktop"; visibleWhen.path = "ojuny.patch.ojuny-pro-desktop.enable"; visibleWhen.equals = true; description = "Enable Stylix theming for the Ojuny Pro session. The existing host scheme and image take priority over the Pro defaults.";
        ojuny.patch.ojuny-pro-desktop.stylix = true;

        assertions = lib.optionals (cfg.enable && (config.ojuny.patches or true)) [
          {
            assertion = hasProDesktop;
            message = "patch-ojuny-pro-desktop: requires inputs.ojuny-pro-desktop. Add github:ojuny-project/ojuny-pro-desktop to the host flake.";
          }
        ];
      };
    };

  flake.modules.nixos.ojuny-pro-desktop-apply =
    { config, lib, ... }:
    let
      cfg = config.ojuny.patch.ojuny-pro-desktop;
      active = cfg.enable && (config.ojuny.patches or true) && hasProDesktop;
    in
    {
      config = lib.mkIf active {
        desktop.ojuny.pro = {
          enable = true;
          preset = cfg.preset;
          wallpaper.preset = cfg.wallpaper;
          stylix.enable = cfg.stylix;
          gdm.enable = false;
        };

        services.displayManager.defaultSession = lib.mkForce "ojuny";
      };
    };
}
