{ lib, ... }:
{
  options.stylix.targets = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule {
        options.enable = lib.mkOption {
          type = lib.types.bool;
          default = false;
        };
      }
    );
    default = { };
  };

  options.programs.emacs.package = lib.mkOption {
    type = lib.types.package;
    default = null;
  };
}
