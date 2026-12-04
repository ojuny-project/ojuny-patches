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
  module = helpers.nixosModule "patch-local-llm" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  enabled =
    extra: nixos (lib.recursiveUpdate { ojuny.patch.local-llm.enable = lib.mkForce true; } extra);
  source = builtins.readFile ../../modules/patches/patch-local-llm.nix;
in
{
  # INVENTORY: patch-local-llm.1.1
  light-nix-patch-local-llm-1-1 = helpers.check "patch-local-llm.1-1" (
    lib.hasInfix "backend = \"llama-cpp\"" source
    && lib.hasInfix "contextSize = 32768" source
    && lib.hasInfix "gpuLayers = 999" source
  );

  # INVENTORY: patch-local-llm.1.2
  light-nix-patch-local-llm-1-2 = helpers.check "patch-local-llm.1-2" (
    lib.hasInfix "modelPath = null" source
    && lib.hasInfix "preloadModels = true" source
    && lib.hasInfix "desktopClient = \"none\"" source
  );

  # INVENTORY: patch-local-llm.1.3
  light-nix-patch-local-llm-1-3 = helpers.check "patch-local-llm.1-3" (
    lib.hasInfix "harness = \"opencode\"" source
    && lib.hasInfix "projectDir = \"repos/nix-flake\"" source
    && lib.hasInfix "lspServers" source
  );

  # INVENTORY: patch-local-llm.1.4
  light-nix-patch-local-llm-1-4 = helpers.check "patch-local-llm.1-4" (lib.hasInfix "mkIf" source);

  # INVENTORY: patch-local-llm.1.5
  light-nix-patch-local-llm-1-5 = helpers.check "patch-local-llm.1-5" (
    lib.hasInfix "services.llama-cpp" source
    && lib.hasInfix "ctx-size" source
    && lib.hasInfix "flash-attn" source
    && lib.hasInfix "models-max" source
  );

  # INVENTORY: patch-local-llm.1.6
  light-nix-patch-local-llm-1-6 = helpers.check "patch-local-llm.1-6" (
    lib.hasInfix "q8_0" source && lib.hasInfix "turbo4" source
  );

  # INVENTORY: patch-local-llm.1.7
  light-nix-patch-local-llm-1-7 = helpers.check "patch-local-llm.1-7" (
    lib.hasInfix "services.ollama" source && lib.hasInfix "rocmOverrideGfx" source
  );

  # INVENTORY: patch-local-llm.1.8
  light-nix-patch-local-llm-1-8 = helpers.check "patch-local-llm.1-8" (
    lib.hasInfix "modelsDir" source
  );

  # INVENTORY: patch-local-llm.1.9
  light-nix-patch-local-llm-1-9 = helpers.check "patch-local-llm.1-9" (
    lib.hasInfix "huggingface" source && lib.hasInfix "ollama" source
  );

  # INVENTORY: patch-local-llm.1.10
  light-nix-patch-local-llm-1-10 = helpers.check "patch-local-llm.1-10" (
    lib.hasInfix "modelPath" source && lib.hasInfix ".gguf" source
  );

  # INVENTORY: patch-local-llm.1.11
  light-nix-patch-local-llm-1-11 = helpers.check "patch-local-llm.1-11" (
    lib.hasInfix "modelName" source && lib.hasInfix "ollamaModel" source
  );

  # INVENTORY: patch-local-llm.1.12
  light-nix-patch-local-llm-1-12 = helpers.check "patch-local-llm.1-12" (
    lib.hasInfix "8080" source && lib.hasInfix "11434" source
  );

  # INVENTORY: patch-local-llm.1.13
  light-nix-patch-local-llm-1-13 = helpers.check "patch-local-llm.1-13" (
    lib.hasInfix "0.0.0.0" source && lib.hasInfix "127.0.0.1" source
  );

  # INVENTORY: patch-local-llm.1.14
  light-nix-patch-local-llm-1-14 = helpers.check "patch-local-llm.1-14" (
    lib.hasInfix "cuda" source && lib.hasInfix "rocm" source && lib.hasInfix "vulkan" source
  );

  # INVENTORY: patch-local-llm.1.15
  light-nix-patch-local-llm-1-15 = helpers.check "patch-local-llm.1-15" (
    lib.hasInfix "videoDrivers" source && lib.hasInfix "amdgpu" source
  );

  # INVENTORY: patch-local-llm.1.16
  light-nix-patch-local-llm-1-16 = helpers.check "patch-local-llm.1-16" (
    lib.hasInfix "effectiveAcceleration" source
  );

  # INVENTORY: patch-local-llm.1.17
  light-nix-patch-local-llm-1-17 = helpers.check "patch-local-llm.1-17" (
    lib.hasInfix "modelPath" source && lib.hasInfix "desktopClientPort" source
  );

  # INVENTORY: patch-local-llm.1.18
  light-nix-patch-local-llm-1-18 = helpers.check "patch-local-llm.1-18" (
    lib.hasInfix "OLLAMA_BASE_URL" source && lib.hasInfix "desktopClientPort" source
  );

  # INVENTORY: patch-local-llm.1.19
  light-nix-patch-local-llm-1-19 = helpers.check "patch-local-llm.1-19" (
    lib.hasInfix "desktopClient == \"jan\"" source
  );

  # INVENTORY: patch-local-llm.1.20
  light-nix-patch-local-llm-1-20 = helpers.check "patch-local-llm.1-20" (
    lib.hasInfix "ojuny-local-llm.md" source && lib.hasInfix "ojuny-local" source
  );

  # INVENTORY: patch-local-llm.1.21
  light-nix-patch-local-llm-1-21 = helpers.check "patch-local-llm.1-21" (
    lib.hasInfix "installLsps" source && lib.hasInfix "lspServers" source
  );

  # INVENTORY: patch-local-llm.1.22
  light-nix-patch-local-llm-1-22 = helpers.check "patch-local-llm.1-22" (
    lib.hasInfix "troubleshoot" source && lib.hasInfix "subagent" source
  );

  # INVENTORY: patch-local-llm.1.23
  light-nix-patch-local-llm-1-23 = helpers.check "patch-local-llm.1-23" (
    lib.hasInfix "agents" source
  );

  # INVENTORY: patch-local-llm.1.24
  light-nix-patch-local-llm-1-24 = helpers.check "patch-local-llm.1-24" (
    lib.hasInfix "osConfig" source
  );
}
