{ lib, ... }:
{
  options.home-manager.sharedModules = lib.mkOption {
    type = lib.types.listOf lib.types.raw;
    default = [ ];
  };

  options.home-manager.users = lib.mkOption {
    type = lib.types.attrsOf lib.types.raw;
    default = { };
  };
}
