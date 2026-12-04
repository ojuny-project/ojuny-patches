{
  pkgs,
  lib,
  nixpkgs,
  home-manager,
  system,
}:
let
  helpers = import ./lib.nix {
    inherit
      pkgs
      lib
      nixpkgs
      home-manager
      system
      ;
  };
  module = helpers.nixosModule "patch-ai-apps" { };
  withChromium = helpers.nixosModule "patch-ai-apps" {
    chromium-webapps = import ./inputs/chromium-webapps.nix;
  };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  nixosChromium =
    extra:
    (helpers.evalSystem {
      module = withChromium;
      inherit extra;
      withHomeManager = true;
    }).config;
  names = config: map lib.getName config.environment.systemPackages;
  hasName = config: name: lib.any (candidate: candidate == name) (names config);
in
{
  # INVENTORY: patch-ai-apps.1.1
  light-nix-patch-ai-apps-1-1 =
    let
      config = nixos { };
    in
    helpers.check "patch-ai-apps.1.1" (
      !config.ojuny.patch.ai-apps.enable
      && !config.ojuny.patch.ai-apps.chatgpt
      && !config.ojuny.patch.ai-apps.t3code
      && !config.ojuny.patch.ai-apps.openclaw
      && !config.ojuny.patch.ai-apps.lmstudio
      && config.ojuny.patch.ai-apps.webApps ? claude
      && config.ojuny.patch.ai-apps.webApps ? perplexity
      && config.ojuny.patch.ai-apps.webApps ? grok
      && config.ojuny.patch.ai-apps.webApps ? hermes
      && !config.ojuny.patch.ai-apps.webApps.claude.enable
      && !config.ojuny.patch.ai-apps.webApps.perplexity.enable
      && !config.ojuny.patch.ai-apps.webApps.grok.enable
      && !config.ojuny.patch.ai-apps.webApps.hermes.enable
    );

  # INVENTORY: patch-ai-apps.1.2
  light-nix-patch-ai-apps-1-2 =
    let
      config = nixos { };
    in
    helpers.check "patch-ai-apps.1.2" (
      !config.ojuny.patch.ai-apps.webApps.claude.enable
      && !config.ojuny.patch.ai-apps.webApps.perplexity.enable
      && !config.ojuny.patch.ai-apps.webApps.grok.enable
      && !config.ojuny.patch.ai-apps.webApps.hermes.enable
    );

  # INVENTORY: patch-ai-apps.1.3
  light-nix-patch-ai-apps-1-3 =
    let
      config = helpers.evalSystem {
        inherit module;
        extra = { };
        withHomeManager = true;
      };
      user = config.config.home-manager.users.test;
    in
    helpers.check "patch-ai-apps.1.3" (
      !(hasName config.config "chatgpt")
      && !(hasName config.config "t3code")
      && !(hasName config.config "openclaw")
      && !(hasName config.config "lmstudio")
      && !(user ? programs.chromium-webapps)
    );

  # INVENTORY: patch-ai-apps.1.4
  light-nix-patch-ai-apps-1-4 =
    let
      config = nixos { ojuny.patch.ai-apps.enable = lib.mkForce true; };
    in
    helpers.check "patch-ai-apps.1.4" (
      !(hasName config "chatgpt")
      && !(hasName config "t3code")
      && !(hasName config "openclaw")
      && !(hasName config "lmstudio")
    );

  # INVENTORY: patch-ai-apps.1.5
  light-nix-patch-ai-apps-1-5 =
    let
      only =
        name:
        let
          config = nixos {
            ojuny.patch.ai-apps.enable = lib.mkForce true;
            ojuny.patch.ai-apps.${name} = lib.mkForce true;
            nixpkgs.config.allowUnfree = true;
          };
          expected = [
            "chatgpt"
            "t3code"
            "openclaw"
            "lmstudio"
          ];
        in
        lib.all (candidate: hasName config candidate == (candidate == name)) expected;
    in
    helpers.check "patch-ai-apps.1.5" (
      only "chatgpt" && only "t3code" && only "openclaw" && only "lmstudio"
    );

  # INVENTORY: patch-ai-apps.1.6
  light-nix-patch-ai-apps-1-6 =
    let
      config = nixos {
        ojuny.patch.ai-apps.enable = lib.mkForce true;
        ojuny.patch.ai-apps.chatgpt = lib.mkForce true;
        nixpkgs.config.allowUnfree = false;
      };
      unfree = pkgs.chatgpt.meta.license.free == false;
      wired = lib.any (package: lib.getName package == "chatgpt") config.environment.systemPackages;
      documented = lib.hasInfix "allowUnfree" (builtins.readFile ../../modules/patches/patch-ai-apps.nix);
    in
    helpers.check "patch-ai-apps.1.6" (unfree && wired && documented);

  # INVENTORY: patch-ai-apps.1.7
  light-nix-patch-ai-apps-1-7 =
    let
      config = nixosChromium {
        ojuny.patch.ai-apps.enable = lib.mkForce true;
        ojuny.patch.ai-apps.webApps.row = {
          enable = true;
          name = "Row";
          url = "https://row.example";
          icon = null;
        };
      };
      webapps = config.home-manager.users.test.programs.chromium-webapps;
    in
    helpers.check "patch-ai-apps.1.7" (
      webapps.enable
      && lib.any (row: row.name == "Row" && row.url == "https://row.example") webapps.webApps
    );

  # INVENTORY: patch-ai-apps.1.8
  light-nix-patch-ai-apps-1-8 =
    let
      config = nixosChromium {
        ojuny.patch.ai-apps.enable = lib.mkForce true;
        ojuny.patch.ai-apps.webApps = lib.mkForce {
          row-a = {
            enable = true;
            name = "Row A";
            url = "https://a.example";
            icon = null;
          };
          row-b = {
            enable = false;
            name = "Row B";
            url = "https://b.example";
            icon = null;
          };
        };
      };
      webapps = config.home-manager.users.test.programs.chromium-webapps.webApps;
    in
    helpers.check "patch-ai-apps.1.8" (
      builtins.length webapps == 1 && (builtins.head webapps).name == "Row A"
    );

  # INVENTORY: patch-ai-apps.1.9
  light-nix-patch-ai-apps-1-9 =
    let
      config = nixosChromium {
        ojuny.patch.ai-apps.enable = lib.mkForce true;
        ojuny.patch.ai-apps.webApps = lib.mkForce {
          with-icon = {
            enable = true;
            name = "With icon";
            url = "https://with.example";
            icon = ./stubs.nix;
          };
          without-icon = {
            enable = true;
            name = "Without icon";
            url = "https://without.example";
            icon = null;
          };
        };
      };
      webapps = config.home-manager.users.test.programs.chromium-webapps.webApps;
      find = name: lib.findFirst (row: row.name == name) null webapps;
    in
    helpers.check "patch-ai-apps.1.9" ((find "With icon" ? icon) && !(find "Without icon" ? icon));

  # INVENTORY: patch-ai-apps.1.10
  light-nix-patch-ai-apps-1-10 =
    let
      config = helpers.evalSystem {
        inherit module;
        withHomeManager = true;
        extra = {
          home-manager.sharedModules = [ ./inputs/chromium-options.nix ];
          ojuny.patch.ai-apps.enable = lib.mkForce true;
          ojuny.patch.ai-apps.webApps.row = {
            enable = true;
            name = "Row";
            url = "https://row.example";
            icon = null;
          };
        };
      };
      user = config.config.home-manager.users.test;
    in
    helpers.check "patch-ai-apps.1.10" (
      !user.programs.chromium-webapps.enable && user.programs.chromium-webapps.webApps == [ ]
    );

  # INVENTORY: patch-ai-apps.1.11
  light-nix-patch-ai-apps-1-11 =
    let
      config = nixosChromium { ojuny.patch.ai-apps.enable = lib.mkForce true; };
      webapps = config.home-manager.users.test.programs.chromium-webapps;
    in
    helpers.check "patch-ai-apps.1.11" (!webapps.enable);

  # INVENTORY: patch-ai-apps.1.12
  light-nix-patch-ai-apps-1-12 =
    let
      config = nixosChromium { ojuny.patch.ai-apps.enable = lib.mkForce true; };
      user = config.home-manager.users.test;
    in
    helpers.check "patch-ai-apps.1.12" (!(builtins.hasAttr "ojuny" user));

  # INVENTORY: patch-ai-apps.1.13
  light-nix-patch-ai-apps-1-13 =
    let
      config = nixosChromium {
        ojuny.patches = false;
        ojuny.patch.ai-apps.enable = lib.mkForce true;
        ojuny.patch.ai-apps.webApps.row = {
          enable = true;
          name = "Row";
          url = "https://row.example";
          icon = null;
        };
      };
      user = config.home-manager.users.test;
    in
    helpers.check "patch-ai-apps.1.13" (
      !(hasName config "chatgpt")
      && !(hasName config "t3code")
      && !(hasName config "openclaw")
      && !(hasName config "lmstudio")
      && !(user.programs ? chromium-webapps)
    );
}
