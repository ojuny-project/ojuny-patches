/*
  @menu
  displayname = "Psuedoterm Desktop";
  icon = "preferences-desktop-symbolic";
  order = 168;
  description = "Psuedoterm desktop session from ojuny-psuedoterm-desktop alongside the normal Ojuny desktop";
  category = "Patches";
  systems = [ "all" ];
*/

# @inputs name = "ojuny-psuedoterm-desktop"; url = "github:ojuny-project/ojuny-psuedoterm-desktop";

{ self, inputs, ... }:
let
  hasPsuedoterm = inputs ? ojuny-psuedoterm-desktop;
  psuedotermNixosModule =
    if !hasPsuedoterm then
      { }
    else
      (inputs.ojuny-psuedoterm-desktop.nixosModules.psuedoterm-desktop-base
        or inputs.ojuny-psuedoterm-desktop.nixosModules.default);
  psuedotermHmModule =
    if !hasPsuedoterm then
      { }
    else
      (inputs.ojuny-psuedoterm-desktop.homeManagerModules.default or { });
in
{
  flake.modules.nixos.patch-ojuny-psuedoterm-desktop =
    { config, lib, ... }:
    {
      options = {
        ojuny.patch.ojuny-psuedoterm-desktop.enable = lib.mkEnableOption "the Psuedoterm desktop session";
      };

      imports = [ self.modules.nixos.ojuny-psuedoterm-desktop-backend ];

      config = {
        # @option widget = "switch"; label = "Psuedoterm Desktop"; group = "Patches"; groupOrder = 0; order = 1; description = "Install the Psuedoterm desktop next to the normal Ojuny session. Keeps the existing display manager and default session.";
        ojuny.patch.ojuny-psuedoterm-desktop.enable = false;

        home-manager.sharedModules = lib.mkIf (
          config.ojuny.patch.ojuny-psuedoterm-desktop.enable && (config.ojuny.patches or true)
        ) [ self.modules.homeManager.ojuny-psuedoterm-desktop-backend ];
      };
    };

  flake.modules.nixos.ojuny-psuedoterm-desktop-backend =
    { config, lib, ... }:
    let
      cfg = config.ojuny.patch.ojuny-psuedoterm-desktop;
      enabled = cfg.enable && (config.ojuny.patches or true);
      active = enabled && hasPsuedoterm;
    in
    {
      imports = [ psuedotermNixosModule ];

      config = {
        assertions = lib.optionals enabled [
          {
            assertion = hasPsuedoterm;
            message = "patch-ojuny-psuedoterm-desktop: requires inputs.ojuny-psuedoterm-desktop. Add github:ojuny-project/ojuny-psuedoterm-desktop to the host flake.";
          }
        ];

        desktop.psuedoterm.enable = lib.mkIf active true;
        services.displayManager.defaultSession = lib.mkIf active (lib.mkForce "ojuny");
      };
    };

  flake.modules.homeManager.ojuny-psuedoterm-desktop-backend =
    { config, lib, osConfig ? { }, ... }:
    let
      active = (osConfig.ojuny.patch.ojuny-psuedoterm-desktop.enable or false)
        && (osConfig.ojuny.patches or true);
    in
    {
      imports = [ psuedotermHmModule ];

      config = lib.mkIf active {
        desktop.psuedoterm.enable = true;
      };
    };
}
