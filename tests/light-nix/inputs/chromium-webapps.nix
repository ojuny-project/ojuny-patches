{
  homeManagerModules.default =
    { lib, ... }:
    {
      options.programs.chromium-webapps = {
        enable = lib.mkEnableOption "chromium web apps";
        webApps = lib.mkOption {
          type = lib.types.listOf (lib.types.attrsOf lib.types.anything);
          default = [ ];
        };
      };
    };
}
