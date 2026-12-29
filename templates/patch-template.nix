# Reference shape for a Patch Creator-compatible patch module.
# This is a skeleton to copy and fill in, not an installable patch.
#
# Shape rules:
# - Keep this @menu header before the first flake.modules binding.
# - The wrapper module declares only the enable option, its @option annotation,
#   the conditional backend imports, and the Home Manager sharedModules link.
# - The NixOS and Home Manager backends use the exact names
#   flake.modules.<kind>.<slug>-backend; replace "example" with the patch slug.
# - Backend bodies contain options = { ... }; and config = { ... }; sections.
# - Declare custom options under ojuny.patch.example.* in backend options.
# - Put annotated option assignments in the backend's plain config = { ... }
#   set. Do not merge config with //. Do not place annotated assignments inside
#   a lib.mkIf body, lib.mkMerge, a list literal, map, forEach, or
#   lib.optionalAttrs. Gate install logic with lib.mkIf on unannotated
#   assignments or by conditionally importing the backend.
# - An option assignment belongs next to the declaration it configures, not in
#   the wrapper config.

/*
  @menu
  displayname = "Example patch";
  icon = "application-x-executable-symbolic";
  order = 100;
  description = "Describe the Example patch.";
  category = "Patches";
  systems = [ "all" ];
*/

# @inputs name = "example-input"; url = "github:owner/example";

{ self, inputs, ... }:

# Optional shared bindings for the wrapper and both backends:
# let
#   exampleValue = "...";
# in

{
  flake.modules.nixos.patch-example =
    args@{ config, lib, pkgs, options, ... }:
    {
      options = {
        ojuny.patch.example.enable = lib.mkEnableOption "the Example patch";
      };

      imports = [
        (lib.mkIf (
          config.ojuny.patch.example.enable && (config.ojuny.patches or true)
        ) (self.modules.nixos.example-backend args))
      ];

      config = {
        # @option widget = "switch"; label = "Example patch"; group = "Patches"; description = "Enable the Example patch.";
        ojuny.patch.example.enable = false;

        home-manager.sharedModules = lib.mkIf (
          config.ojuny.patch.example.enable && (config.ojuny.patches or true)
        ) [ self.modules.homeManager.example-backend ];
      };
    };

  flake.modules.nixos.example-backend =
    { config, lib, pkgs, options, ... }:
    let
      cfg = config.ojuny.patch.example;
      active = cfg.enable && (config.ojuny.patches or true);
    in
    {
      options = {
        ojuny.patch.example.option = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "Describe the example option.";
        };
      };

      config = {
        # @option widget = "switch"; label = "Example option"; group = "Example"; description = "Describe the example option.";
        ojuny.patch.example.option = false;

        # Gate system configuration on the patch enable state, for example:
        # services.example.enable = lib.mkIf active true;
      };
    };

  flake.modules.homeManager.example-backend =
    { config, lib, pkgs, osConfig ? { }, options, ... }:
    let
      cfg = osConfig.ojuny.patch.example or { };
      active = (cfg.enable or false) && (osConfig.ojuny.patches or true);
    in
    {
      options = {
        # ojuny.patch.example.homeOption = lib.mkOption {
        #   type = lib.types.bool;
        #   default = false;
        #   description = "Describe the example home option.";
        # };
      };

      config = {
        # @option widget = "switch"; label = "Example home option"; group = "Example"; description = "Describe the example home option.";
        # ojuny.patch.example.homeOption = false;

        # programs.example.enable = lib.mkIf active true;
      };
    };
}
