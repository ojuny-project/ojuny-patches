/*
  @menu
  displayname = "Obunny Desktop";
  icon = "preferences-desktop-symbolic";
  order = 167;
  description = "Obunny desktop session from obunny-desktop alongside the normal Ojuny desktop";
  category = "Patches";
  systems = [ "all" ];
*/

# @inputs name = "obunny-desktop"; url = "github:ojuny-project/obunny-desktop";

{ self, inputs, ... }:
let
  hasObunny = inputs ? obunny-desktop;
  obunnyModule =
    if !hasObunny then
      { }
    else
      (inputs.obunny-desktop.nixosModules.obunny-desktop-base
        or inputs.obunny-desktop.nixosModules.default);
in
{
  flake.modules.nixos.patch-obunny-desktop =
    { config, lib, ... }:
    {
      options = {
        ojuny.patch.obunny-desktop.enable = lib.mkEnableOption "the Obunny desktop session";
      };

      imports = [ self.modules.nixos.obunny-desktop-backend ];

      config = {
        # @option widget = "switch"; label = "Obunny Desktop"; group = "Patches"; groupOrder = 0; order = 1; description = "Install the Obunny desktop next to the normal Ojuny session. Keeps the existing display manager and default session.";
        ojuny.patch.obunny-desktop.enable = false;
      };
    };

  flake.modules.nixos.obunny-desktop-backend =
    { config, lib, pkgs, options, ... }:
    let
      cfg = config.ojuny.patch.obunny-desktop;
      enabled = cfg.enable && (config.ojuny.patches or true);
      active = enabled && hasObunny;

      appModule = lib.types.submodule {
        options = {
          package = lib.mkOption {
            type = lib.types.nonEmptyStr;
            description = "Nixpkgs attribute path for the application package, for example firefox or gnome.nautilus.";
          };
          desktop = lib.mkOption {
            type = lib.types.nonEmptyStr;
            description = "Desktop entry file name under share/applications.";
          };
          icon = lib.mkOption {
            type = lib.types.nonEmptyStr;
            description = "Icon name used by the icon theme generator.";
          };
          category = lib.mkOption {
            type = lib.types.enum [
              "stop"
              "session"
              "learn"
              "view"
              "tools"
              "edit"
              "play"
              "other"
            ];
            default = "other";
            description = "Semantic category color role.";
          };
        };
      };

      resolveApp = app: {
        package = lib.getAttrFromPath (lib.splitString "." app.package) pkgs;
        inherit (app) desktop icon category;
      };

      nixSettingsGuiApp = {
        package = config.services.nix-settings-gui.package;
        desktop = "org.nix_settings_gui.NixSettingsGui.desktop";
        icon = "preferences-system";
        category = "session";
      };

      terminalApp = {
        package = pkgs.ghostty;
        desktop = "com.mitchellh.ghostty.desktop";
        icon = "com.mitchellh.ghostty";
        category = "tools";
      };
    in
    {
      

      options = {
        ojuny.patch.obunny-desktop = {
          greeter = lib.mkOption {
            type = lib.types.bool;
            default = false;
            description = "Enable the Obunny GDM greeter and display manager. Disabled by default so the mainline Ojuny greeter remains in place.";
          };

          stylix = lib.mkOption {
            type = lib.types.bool;
            default = false;
            description = "Apply the Obunny Stylix defaults for palette, wallpaper, fonts and icons with override priority over host Stylix settings when enabled. Off by default so the host Ojuny theme stays in control.";
          };

          gnomeApps = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Install and allowlist the basic GNOME application set.";
          };

          terminal = lib.mkOption {
            type = lib.types.bool;
            default = false;
            description = "Add the Ghostty terminal to the Obunny drawer application set.";
          };

          apps = lib.mkOption {
            type = lib.types.listOf appModule;
            default = [ ];
            description = "Extra applications shown in the Obunny drawer. The package is a nixpkgs attribute path such as firefox or gnome.nautilus.";
          };

          waybar = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Enable the Obunny bottom bar.";
          };

          drawer = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Enable the Obunny app drawer.";
          };

          drawerColumns = lib.mkOption {
            type = lib.types.ints.positive;
            default = 6;
            description = "Number of icon columns in the Obunny app drawer.";
          };

          drawerIconSize = lib.mkOption {
            type = lib.types.ints.positive;
            default = 64;
            description = "Icon size in pixels in the Obunny app drawer.";
          };

          powerMenu = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Enable the Obunny power menu.";
          };

          lock = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Enable the Obunny lock screen.";
          };

          screenshot = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Enable the Obunny screenshot helper.";
          };

          clipboard = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Enable the Obunny clipboard history.";
          };

          osk = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Enable the Obunny on-screen keyboard.";
          };

          rotation = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Enable Obunny auto rotation.";
          };

          rotationOutputs = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = [ ];
            description = "Output names for rotation; empty auto-detects from wlr-randr.";
          };

          nixSettingsGui = lib.mkOption {
            type = lib.types.bool;
            default = false;
            description = "Add nix-settings-gui to the Obunny drawer. This gives the session full system configuration capability; leave off for a restricted session.";
          };
        };
      };

      config = {

        imports = [ obunnyModule ];

        # @option widget = "switch"; label = "GDM greeter"; group = "Desktop"; groupOrder = 10; order = 10; visibleWhen.path = "ojuny.patch.obunny-desktop.enable"; visibleWhen.equals = true; description = "Enable the Obunny GDM greeter and display manager. Off by default so the mainline Ojuny greeter stays in use.";
        ojuny.patch.obunny-desktop.greeter = false;

        # @option widget = "switch"; label = "Bottom bar"; group = "Desktop"; groupOrder = 10; order = 20; visibleWhen.path = "ojuny.patch.obunny-desktop.enable"; visibleWhen.equals = true; description = "Show the Obunny bottom bar with the clock, overview, drawer, keyboard, power, screenshot, notification and close buttons.";
        ojuny.patch.obunny-desktop.waybar = true;

        # @option widget = "switch"; label = "Obunny Stylix defaults"; group = "Desktop"; groupOrder = 10; order = 30; visibleWhen.path = "ojuny.patch.obunny-desktop.enable"; visibleWhen.equals = true; description = "Apply the Obunny Stylix defaults for palette, wallpaper, fonts and icons with override priority over host Stylix settings when enabled. Off by default so the host Ojuny theme stays in control.";
        ojuny.patch.obunny-desktop.stylix = false;

        # @option widget = "switch"; label = "GNOME applications"; group = "Applications"; groupOrder = 20; order = 10; visibleWhen.path = "ojuny.patch.obunny-desktop.enable"; visibleWhen.equals = true; description = "Install the basic GNOME application set and add it to the Obunny drawer allowlist.";
        ojuny.patch.obunny-desktop.gnomeApps = true;

        # @option widget = "switch"; label = "Terminal"; group = "Applications"; groupOrder = 20; order = 15; visibleWhen.path = "ojuny.patch.obunny-desktop.enable"; visibleWhen.equals = true; description = "Add the Ghostty terminal to the Obunny drawer application set.";
        ojuny.patch.obunny-desktop.terminal = false;

        # @option widget = "table-list"; label = "Extra applications"; group = "Applications"; groupOrder = 20; order = 20; columns = [ "package" "desktop" "icon" "category" ]; columnTypes = [ "str" "str" "str" "dropdown" ]; choices = [ "stop" "session" "learn" "view" "tools" "edit" "play" "other" ]; addLabel = "Add application"; visibleWhen.path = "ojuny.patch.obunny-desktop.enable"; visibleWhen.equals = true; description = "Applications added to the Obunny drawer. package is a nixpkgs attribute path such as firefox or gnome.nautilus; desktop is the desktop entry file name; icon is the icon name used by the tile generator; category selects the color role.";
        ojuny.patch.obunny-desktop.apps = [ ];

        # @option widget = "switch"; label = "nix-settings-gui"; group = "Applications"; groupOrder = 20; order = 30; visibleWhen.path = "ojuny.patch.obunny-desktop.enable"; visibleWhen.equals = true; description = "Add nix-settings-gui to the Obunny drawer. This gives the session full system configuration access through the settings GUI and rebuild flow; leave off for a restricted session.";
        ojuny.patch.obunny-desktop.nixSettingsGui = false;

        # @option widget = "switch"; label = "App drawer"; group = "Drawer"; groupOrder = 30; order = 10; visibleWhen.path = "ojuny.patch.obunny-desktop.enable"; visibleWhen.equals = true; description = "Enable the Obunny app drawer.";
        ojuny.patch.obunny-desktop.drawer = true;

        # @option widget = "spin"; label = "Drawer columns"; group = "Drawer"; groupOrder = 30; order = 20; min = 1; max = 12; visibleWhen.path = "ojuny.patch.obunny-desktop.enable"; visibleWhen.equals = true; description = "Number of icon columns in the Obunny app drawer.";
        ojuny.patch.obunny-desktop.drawerColumns = 6;

        # @option widget = "spin"; label = "Drawer icon size"; group = "Drawer"; groupOrder = 30; order = 30; min = 16; max = 256; unit = "px"; visibleWhen.path = "ojuny.patch.obunny-desktop.enable"; visibleWhen.equals = true; description = "Icon size in pixels in the Obunny app drawer.";
        ojuny.patch.obunny-desktop.drawerIconSize = 64;

        # @option widget = "switch"; label = "Power menu"; group = "Session helpers"; groupOrder = 40; order = 10; visibleWhen.path = "ojuny.patch.obunny-desktop.enable"; visibleWhen.equals = true; description = "Enable the Obunny power menu.";
        ojuny.patch.obunny-desktop.powerMenu = true;

        # @option widget = "switch"; label = "Lock screen"; group = "Session helpers"; groupOrder = 40; order = 20; visibleWhen.path = "ojuny.patch.obunny-desktop.enable"; visibleWhen.equals = true; description = "Enable the Obunny lock screen.";
        ojuny.patch.obunny-desktop.lock = true;

        # @option widget = "switch"; label = "Screenshot helper"; group = "Session helpers"; groupOrder = 40; order = 30; visibleWhen.path = "ojuny.patch.obunny-desktop.enable"; visibleWhen.equals = true; description = "Enable the Obunny screenshot helper.";
        ojuny.patch.obunny-desktop.screenshot = true;

        # @option widget = "switch"; label = "Clipboard history"; group = "Session helpers"; groupOrder = 40; order = 40; visibleWhen.path = "ojuny.patch.obunny-desktop.enable"; visibleWhen.equals = true; description = "Enable the Obunny clipboard history.";
        ojuny.patch.obunny-desktop.clipboard = true;

        # @option widget = "switch"; label = "On-screen keyboard"; group = "Session helpers"; groupOrder = 40; order = 50; visibleWhen.path = "ojuny.patch.obunny-desktop.enable"; visibleWhen.equals = true; description = "Enable the Obunny on-screen keyboard.";
        ojuny.patch.obunny-desktop.osk = true;

        # @option widget = "switch"; label = "Auto rotation"; group = "Session helpers"; groupOrder = 40; order = 60; visibleWhen.path = "ojuny.patch.obunny-desktop.enable"; visibleWhen.equals = true; description = "Enable Obunny auto rotation.";
        ojuny.patch.obunny-desktop.rotation = true;

        # @option widget = "list"; label = "Rotation outputs"; group = "Session helpers"; groupOrder = 40; order = 70; itemLabel = "Output"; addLabel = "Add output"; visibleWhen.path = "ojuny.patch.obunny-desktop.enable"; visibleWhen.equals = true; description = "Output names for rotation. Empty auto-detects outputs from wlr-randr.";
        ojuny.patch.obunny-desktop.rotationOutputs = [ ];

        assertions = lib.optionals enabled [
          {
            assertion = hasObunny;
            message = "patch-obunny-desktop: requires inputs.obunny-desktop. Add github:ojuny-project/obunny-desktop to the host flake.";
          }
          {
            assertion = !cfg.nixSettingsGui || (options ? services.nix-settings-gui);
            message = "patch-obunny-desktop: nixSettingsGui requires the mainline services.nix-settings-gui module.";
          }
        ];

        desktop.obunny = lib.mkIf active {
          enable = true;
          greeter.enable = cfg.greeter;
          stylix.enable = cfg.stylix;
          gnomeApps.enable = cfg.gnomeApps;
          apps =
            map resolveApp cfg.apps
            ++ lib.optional cfg.terminal terminalApp
            ++ lib.optional (cfg.nixSettingsGui && options ? services.nix-settings-gui) nixSettingsGuiApp;
          waybar.enable = cfg.waybar;
          drawer = {
            enable = cfg.drawer;
            columns = cfg.drawerColumns;
            iconSize = cfg.drawerIconSize;
          };
          powerMenu.enable = cfg.powerMenu;
          lock.enable = cfg.lock;
          screenshot.enable = cfg.screenshot;
          clipboard.enable = cfg.clipboard;
          osk.enable = cfg.osk;
          rotation = {
            enable = cfg.rotation;
            outputs = cfg.rotationOutputs;
          };
        };

        services.displayManager.defaultSession = lib.mkIf active (lib.mkForce "ojuny");
      };
    };
}
