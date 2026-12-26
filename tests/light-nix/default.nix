{
  self,
  pkgs,
  lib,
  nixpkgs,
  home-manager,
  system,
}:
let
  arguments = {
    inherit
      pkgs
      lib
      nixpkgs
      home-manager
      system
      ;
  };
  flakeArguments = arguments // {
    inherit self;
  };
in
(import ./flake.nix flakeArguments)
// (import ./patch-ai-apps.nix arguments)
// (import ./patch-aux-hardware.nix arguments)
// (import ./patch-custom-fastfetch.nix arguments)
// (import ./patch-databases.nix arguments)
// (import ./patch-desktop-scratchpad.nix arguments)
// (import ./patch-distrobox.nix arguments)
// (import ./patch-flatpak.nix arguments)
// (import ./patch-impermanence.nix arguments)
// (import ./patch-kernel-config.nix arguments)
// (import ./patch-nixshell.nix arguments)
// (import ./patch-nixvim.nix arguments)
// (import ./patch-ojuny-agent.nix arguments)
// (import ./patch-advanced-hardware-tools.nix arguments)
// (import ./patch-audio-advanced.nix arguments)
// (import ./patch-battlenet.nix arguments)
// (import ./patch-cloud-storage.nix arguments)
// (import ./patch-cross-platform-build.nix arguments)
// (import ./patch-development.nix arguments)
// (import ./patch-dictation.nix arguments)
// (import ./patch-docker.nix arguments)
// (import ./patch-emacs.nix arguments)
// (import ./patch-fido2.nix arguments)
// (import ./patch-gaming-launchers.nix arguments)
// (import ./patch-geforce-now.nix arguments)
// (import ./patch-home-snapshots.nix arguments)
// (import ./patch-hooks.nix arguments)
// (import ./patch-helix.nix arguments)
// (import ./patch-moonlight-sunshine.nix arguments)
// (import ./patch-multi-kernel.nix arguments)
// (import ./patch-password-manager.nix arguments)
// (import ./patch-print-scan.nix arguments)
// (import ./patch-local-llm.nix arguments)
// (import ./patch-prismlauncher.nix arguments)
// (import ./patch-remote-desktop.nix arguments)
// (import ./patch-screenrecord.nix arguments)
// (import ./patch-virtualization.nix arguments)
// (import ./patch-retroarch.nix arguments)
// (import ./patch-secondary-desktop.nix arguments)
// (import ./patch-secrets.nix arguments)
// (import ./patch-shell-functions.nix arguments)
// (import ./patch-signal.nix arguments)
// (import ./patch-ssh-tools.nix arguments)
// (import ./patch-transcoding.nix arguments)
// (import ./patch-zed.nix arguments)
// (import ./patch-zen-browser.nix arguments)
