/*
  @menu
  displayname = "Flatpak";
  icon = "system-software-install-symbolic";
  order = 20;
  description = "Sandboxed application distribution with the Bazaar store";
  category = "Patches";
  systems = [ "all" ];
*/

{ self, ... }:

{

  flake.modules.nixos."patch-flatpak" =
    args@{ config, lib, pkgs, ... }:
    {
      options = {
        ojuny.patch.flatpak.enable = lib.mkEnableOption "the Flatpak patch";
      };

      imports = [
        (lib.mkIf (
          config.ojuny.patch.flatpak.enable && (config.ojuny.patches or true)
        ) (self.modules.nixos.flatpak-backend args))
      ];

      config = {
        # @option widget = "switch"; label = "Flatpak patch"; group = "Patches"; description = "Enable Flatpak and the Bazaar application store.";
        ojuny.patch.flatpak.enable = false;
      };
    };

  flake.modules.nixos.flatpak-backend =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      config = {
        # @option widget = "switch"; label = "Flatpak service"; group = "Flatpak"; description = "Enable the Flatpak service and its xdg portal integration. Bazaar prompts to add the Flathub remote on first launch; this patch does not add a remote by itself.";
        services.flatpak.enable = true;

        environment.systemPackages = lib.mkIf config.services.flatpak.enable [ pkgs.bazaar ];
      };
    };

}
