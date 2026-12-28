/*
  @menu
  displayname = "Impermanence";
  icon = "drive-harddisk-symbolic";
  order = 90;
  description = "Ephemeral root with persisted paths";
  category = "Patches";
  systems = [ "all" ];
*/

# @inputs name = "impermanence"; url = "github:nix-community/impermanence";

{ self, inputs, ... }:
let
  hasImpermanence = inputs ? impermanence;
in
{
  flake.modules.nixos.patch-impermanence =
    {
      config,
      lib,
      ...
    }:
    {
      options = {
        ojuny.patch.impermanence = {
          enable = lib.mkEnableOption "the impermanence patch";
        };
      };

      imports =
        lib.optional hasImpermanence inputs.impermanence.nixosModules.impermanence
        ++ [ self.modules.nixos.impermanence-backend ];

      config = {
        # @option widget = "switch"; label = "Impermanence"; group = "Patches"; description = "Enable the Impermanence patch.";
        ojuny.patch.impermanence.enable = false;
      };
    };

  flake.modules.nixos.impermanence-backend =
    {
      config,
      lib,
      ...
    }:
    let
      cfg = config.ojuny.patch.impermanence;
    in
    {
      options = {
        ojuny.patch.impermanence.persistPath = lib.mkOption {
          type = lib.types.str;
          default = "/persist";
          description = "Mount point that contains the persisted paths.";
        };
      };

      config = lib.mkMerge [
        (lib.mkIf (cfg.enable && hasImpermanence) {
          environment.persistence.${cfg.persistPath}.hideMounts = true;
        })
        (lib.mkIf cfg.enable {
          assertions = [
            {
              assertion = hasImpermanence;
              message = "ojuny.patch.impermanence requires inputs.impermanence. Add github:nix-community/impermanence to the host flake.";
            }
          ];
        })
      ];
    };
}
