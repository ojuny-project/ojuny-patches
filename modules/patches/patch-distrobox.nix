/*
  @menu
  displayname = "Distrobox";
  icon = "application-x-executable-symbolic";
  order = 32;
  description = "Container-based distro environments backed by Podman";
  category = "Patches";
  systems = [ "all" ];
*/

{ self, ... }:

{

  flake.modules.nixos.patch-distrobox =
    { config, lib, ... }:
    {
      options = {
        ojuny.patch.distrobox.enable = lib.mkEnableOption "the Distrobox patch";
      };

      imports = [ self.modules.nixos.distrobox-backend ];

      config = {
        # @option widget = "switch"; label = "Distrobox patch"; group = "Patches"; description = "Enable Podman and install Distrobox.";
        ojuny.patch.distrobox.enable = false;
      };
    };

  flake.modules.nixos.distrobox-backend =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      active = config.ojuny.patch.distrobox.enable && (config.ojuny.patches or true);
      cfg = config.ojuny.patch.distrobox // {
        enable = active;
      };
    in
    {
      options = {
        ojuny.patch.distrobox.dockerCompat = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Provide a Docker-compatible Podman socket.";
        };
      };

      config = {
        # @option widget = "switch"; label = "Docker compatibility"; group = "Distrobox"; visibleWhen.path = "ojuny.patch.distrobox.enable"; visibleWhen.equals = true; description = "Provide a Docker-compatible Podman socket.";
        ojuny.patch.distrobox.dockerCompat = true;

        virtualisation.podman.enable = lib.mkIf cfg.enable true;
        virtualisation.podman.dockerCompat = lib.mkIf cfg.enable cfg.dockerCompat;

        environment.systemPackages = lib.mkIf cfg.enable [ pkgs.distrobox ];
      };
    };

}
