/*
  @menu
  displayname = "Cross-platform build";
  icon = "applications-system-symbolic";
  order = 75;
  description = "Pre-build x86_64 or aarch64 store items on the host";
  category = "Patches";
  systems = [ "all" ];
*/

{ self, inputs, ... }:

{
  flake.modules.nixos."patch-cross-platform-build" =
    { config, lib, ... }:
    {
      options.ojuny.patch.cross-platform-build = {
        enable = lib.mkEnableOption "the cross-platform build patch";
        x86_64 = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "Provide build compatibility for x86_64-linux store items.";
        };
        aarch64 = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "Provide build compatibility for aarch64-linux store items.";
        };
      };

      imports = [ self.modules.nixos.cross-platform-build-backend ];

      config = {
        # @option widget = "switch"; label = "Cross-platform build"; group = "Patches"; description = "Configure the host to build store items for another platform for distribution through a cache. The selected current host platform has no effect.";
        ojuny.patch.cross-platform-build.enable = false;

        # @option widget = "switch"; label = "x86_64"; group = "Platforms"; groupOrder = 20; order = 10; visibleWhen.path = "ojuny.patch.cross-platform-build.enable"; visibleWhen.equals = true; description = "Build x86_64-linux store items with nix build. Has no effect on x86_64 hosts; on aarch64 hosts it registers FEX binfmt when nixpkgs-fexwrapped is available, otherwise QEMU binfmt.";
        ojuny.patch.cross-platform-build.x86_64 = false;

        # @option widget = "switch"; label = "aarch64"; group = "Platforms"; groupOrder = 20; order = 20; visibleWhen.path = "ojuny.patch.cross-platform-build.enable"; visibleWhen.equals = true; description = "Build aarch64-linux store items with nix build. Has no effect on aarch64 hosts; on x86_64 hosts it enables QEMU binfmt for aarch64-linux.";
        ojuny.patch.cross-platform-build.aarch64 = false;
      };
    };

  flake.modules.nixos.cross-platform-build-backend =
    {
      config,
      lib,
      pkgs,
      utils,
      ...
    }:
    let
      cfg = config.ojuny.patch.cross-platform-build;
      hostSystem = pkgs.stdenv.hostPlatform.system;
      selectedPlatforms =
        lib.optional cfg.x86_64 "x86_64-linux"
        ++ lib.optional cfg.aarch64 "aarch64-linux";
      foreignPlatforms = builtins.filter (platform: platform != hostSystem) selectedPlatforms;
      active = cfg.enable && (config.ojuny.patches or true);
      supportedHost = builtins.elem hostSystem [
        "x86_64-linux"
        "aarch64-linux"
      ];
      aarch64OnX86 =
        hostSystem == "x86_64-linux" && builtins.elem "aarch64-linux" foreignPlatforms;
      x86OnAarch64 =
        hostSystem == "aarch64-linux" && builtins.elem "x86_64-linux" foreignPlatforms;
      fexAvailable =
        inputs ? nixpkgs-fexwrapped
        && builtins.hasAttr "packages" inputs.nixpkgs-fexwrapped
        && builtins.hasAttr "aarch64-linux" inputs.nixpkgs-fexwrapped.packages
        && builtins.hasAttr "fex" inputs.nixpkgs-fexwrapped.packages.aarch64-linux;
      fexPackage =
        if fexAvailable then inputs.nixpkgs-fexwrapped.packages.aarch64-linux.fex else null;
      useFex = active && x86OnAarch64 && fexAvailable;
      useQemu = active && (aarch64OnX86 || (x86OnAarch64 && !fexAvailable));
      qemuPlatform = if x86OnAarch64 then "x86_64-linux" else "aarch64-linux";
    in
    {
      config = lib.mkIf active (
        lib.mkMerge [
          {
            assertions = [
              {
                assertion = supportedHost;
                message = "patch-cross-platform-build supports x86_64-linux and aarch64-linux hosts only.";
              }
            ];
          }

          (lib.mkIf useQemu {
            boot.binfmt.emulatedSystems = [ qemuPlatform ];
          })

          (lib.mkIf useFex {
            boot.binfmt.registrations = {
              FEX-x86_64 = utils.binfmtMagics.x86_64-linux // {
                interpreter = "${fexPackage}/bin/FEX";
                preserveArgvZero = true;
                openBinary = true;
                matchCredentials = true;
                fixBinary = true;
              };
              FEX-x86 = utils.binfmtMagics.i386-linux // {
                interpreter = "${fexPackage}/bin/FEX";
                preserveArgvZero = true;
                openBinary = true;
                matchCredentials = true;
                fixBinary = true;
              };
            };

            nix.settings.extra-platforms = [
              "x86_64-linux"
              "i686-linux"
            ];

            nix.settings.extra-sandbox-paths = [
              "/run/binfmt"
              "${fexPackage}"
            ];
          })
        ]
      );
    };
}
