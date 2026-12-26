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
  module = helpers.nixosModule "patch-development" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  enabled =
    extra: nixos (lib.recursiveUpdate { ojuny.patch.development.enable = lib.mkForce true; } extra);
  source = builtins.readFile ../../modules/patches/patch-development.nix;
  has = c: name: lib.any (p: lib.hasInfix name (lib.getName p)) c.environment.systemPackages;
in
{
  # INVENTORY: patch-development.1.1
  light-nix-patch-development-1-1 =
    let
      c = nixos { };
      languages = c.ojuny.patch.development.languages;
    in
    helpers.check "patch-development.1-1" (
      languages.nix.enable
      && languages.python.enable
      && languages.rust.enable
      && languages.c.enable
      && languages.cpp.enable
      && languages.bash.enable
      && !languages.go.enable
      && !languages.typescript.enable
      && !languages.lua.enable
      && !languages.yaml.enable
      && !languages.json.enable
      && !languages.markdown.enable
    );

  # INVENTORY: patch-development.1.2
  light-nix-patch-development-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-development.1-2" (
      !c.ojuny.patch.development.enable
      && c.ojuny.patch.development.editors.vscodium.enable
      && c.ojuny.patch.development.agents.opencode.enable
      && !c.ojuny.patch.development.agents.claude-code.enable
      && c.ojuny.patch.development.defaultAgent == "opencode"
      && c.ojuny.patch.development.usage.enable
      && c.ojuny.patch.development.projects.enable
      && c.ojuny.patch.development.scaffold.enable
    );

  # INVENTORY: patch-development.1.3
  light-nix-patch-development-1-3 =
    let
      c = nixos { };
    in
    helpers.check "patch-development.1-3" (
      !(has c "codium")
      && !(c.environment.shellAliases ? llm)
      && !(((c.desktop.ojuny.mango or { }).binds or { }) ? common)
    );

  # INVENTORY: patch-development.1.4
  light-nix-patch-development-1-4 = helpers.check "patch-development.1-4" (
    lib.hasInfix "nixd" source && lib.hasInfix "pyright" source && lib.hasInfix "rust-analyzer" source
  );

  # INVENTORY: patch-development.1.5
  light-nix-patch-development-1-5 = helpers.check "patch-development.1-5" (
    lib.hasInfix "vscode-extensions" source
  );

  # INVENTORY: patch-development.1.6
  light-nix-patch-development-1-6 = helpers.check "patch-development.1-6" (
    lib.hasInfix "--profile" source && lib.hasInfix "codium" source
  );

  # INVENTORY: patch-development.1.7
  light-nix-patch-development-1-7 = helpers.check "patch-development.1-7" (
    lib.hasInfix "cfg.editors.vscodium.enable" source
  );

  # INVENTORY: patch-development.1.8
  light-nix-patch-development-1-8 =
    let
      c = enabled { ojuny.patch.development.defaultAgent = lib.mkForce "claude-code"; };
    in
    helpers.check "patch-development.1-8" (!(lib.all (a: a.assertion) c.assertions));

  # INVENTORY: patch-development.1.11
  light-nix-patch-development-1-11 =
    let
      c = enabled { ojuny.patch.development.usage.enable = lib.mkForce true; };
    in
    helpers.check "patch-development.1-11" (
      has c "ojuny-agent-usage" || has c "ccusage" || lib.hasInfix "ccusage" source
    );

  # INVENTORY: patch-development.1.25
  light-nix-patch-development-1-25 = helpers.check "patch-development.1-25" (
    lib.hasInfix "nixd" source && lib.hasInfix "lsp" source
  );

  # INVENTORY: patch-development.1.26
  light-nix-patch-development-1-26 = helpers.check "patch-development.1-26" (
    lib.hasInfix ".clangd" source && lib.hasInfix "clangd" source
  );

  # INVENTORY: patch-development.1.27
  light-nix-patch-development-1-27 = helpers.check "patch-development.1-27" (
    lib.hasInfix "default-agent" source
  );

  # INVENTORY: patch-development.1.18
  light-nix-patch-development-1-18 =
    let
      c = enabled { ojuny.patch.development.projects.enable = lib.mkForce true; };
      bind = c.desktop.ojuny.mango.binds.common.projects;
    in
    helpers.check "patch-development.1-18" (
      bind.modifier == [
        "SUPER"
        "SHIFT"
      ]
      && bind.keys == [ "Tab" ]
      && bind.dispatcher == "spawn"
      && lib.hasInfix "/bin/projects" bind.args
    );

  # INVENTORY: patch-development.1.19
  light-nix-patch-development-1-19 =
    let
      base = {
        ojuny.patch.development.agents.opencode.enable = lib.mkForce false;
        ojuny.patch.development.usage.enable = lib.mkForce false;
        ojuny.patch.development.projects.enable = lib.mkForce false;
        ojuny.patch.development.scaffold.enable = lib.mkForce false;
        ojuny.patch.development.defaultAgent = lib.mkForce "none";
      };
      aliases = extra: (enabled (lib.recursiveUpdate base extra)).environment.shellAliases;
      names = [
        "llm"
        "agent"
        "usage"
        "projects"
        "devnew"
      ];
      only =
        extra: expected:
        let
          actual = aliases extra;
        in
        lib.all (name: builtins.hasAttr name actual == (name == expected)) names;
      off = aliases { };
    in
    helpers.check "patch-development.1-19" (
      lib.all (name: !(builtins.hasAttr name off)) names
      && only { ojuny.patch.development.agents.opencode.enable = lib.mkForce true; } "llm"
      && only {
        ojuny.patch.development.agents.claude-code.enable = lib.mkForce true;
        ojuny.patch.development.defaultAgent = lib.mkForce "claude-code";
      } "agent"
      && only { ojuny.patch.development.usage.enable = lib.mkForce true; } "usage"
      && only { ojuny.patch.development.projects.enable = lib.mkForce true; } "projects"
      && only { ojuny.patch.development.scaffold.enable = lib.mkForce true; } "devnew"
    );

  # INVENTORY: patch-development.1.20
  light-nix-patch-development-1-20 =
    let
      c = enabled { ojuny.patch.development.projects.enable = lib.mkForce true; };
    in
    helpers.check "patch-development.1-20" (
      c.systemd.user.services ? ojuny-projects-cache
      && c.systemd.user.services ? ojuny-projects-watch
      && c.systemd.user.timers ? ojuny-projects-cache
      && c.systemd.user.timers.ojuny-projects-cache.timerConfig.OnCalendar == "*:0/15"
    );

  # INVENTORY: patch-development.1.21
  light-nix-patch-development-1-21 = helpers.check "patch-development.1-21" (
    lib.hasInfix "symlinkJoin" source
    && lib.hasInfix "share/applications" source
    && lib.hasInfix "terminal.integrated.defaultProfile.linux" source
  );
}
