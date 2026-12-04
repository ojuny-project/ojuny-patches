{ lib, ... }:
{
  options.ojuny.patches = lib.mkOption {
    type = lib.types.bool;
    default = true;
  };

  options.ojuny.gpu = lib.mkOption {
    type = lib.types.attrsOf lib.types.anything;
    default = { };
  };

  options.ojuny.browser.command = lib.mkOption {
    type = lib.types.nullOr lib.types.str;
    default = null;
  };

  options.desktop = lib.mkOption {
    type = lib.types.attrsOf lib.types.anything;
    default = { };
  };

  options.stylix = lib.mkOption {
    type = lib.types.attrsOf lib.types.anything;
    default = { };
  };

  options.services.lock = lib.mkOption {
    type = lib.types.attrsOf lib.types.anything;
    default = { };
  };
}
