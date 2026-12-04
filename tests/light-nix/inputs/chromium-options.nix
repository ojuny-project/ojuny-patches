{ lib, ... }:
{
  options.programs.chromium-webapps = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
    };
    webApps = lib.mkOption {
      type = lib.types.listOf (lib.types.attrsOf lib.types.anything);
      default = [ ];
    };
  };
}
