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
  module = helpers.nixosModule "patch-virtualization" { };
  nixos = extra: (helpers.evalSystem { inherit module extra; }).config;
  enabled = extra: nixos (lib.recursiveUpdate { ojuny.patch.virt.enable = lib.mkForce true; } extra);
in
{
  # INVENTORY: patch-virtualization.1.1
  light-nix-patch-virtualization-1-1 =
    let
      c = nixos { };
    in
    helpers.check "patch-virtualization.1.1" (!c.ojuny.patch.virt.enable);

  # INVENTORY: patch-virtualization.1.2
  light-nix-patch-virtualization-1-2 =
    let
      c = nixos { };
    in
    helpers.check "patch-virtualization.1.2" (
      !c.virtualisation.libvirtd.enable
      && !c.programs.virt-manager.enable
      && !c.virtualisation.spiceUSBRedirection.enable
    );

  # INVENTORY: patch-virtualization.1.3
  light-nix-patch-virtualization-1-3 =
    let
      c = enabled { };
    in
    helpers.check "patch-virtualization.1.3" (
      c.virtualisation.libvirtd.enable
      && c.virtualisation.libvirtd.onBoot == "start"
      && c.virtualisation.libvirtd.onShutdown == "suspend"
      && c.programs.virt-manager.enable
    );

  # INVENTORY: patch-virtualization.1.4
  light-nix-patch-virtualization-1-4 =
    let
      c = enabled { };
    in
    helpers.check "patch-virtualization.1.4" (
      !c.virtualisation.libvirtd.qemu.swtpm.enable
      && !c.virtualisation.spiceUSBRedirection.enable
      && c.virtualisation.libvirtd.qemu.vhostUserPackages == [ pkgs.virtiofsd ]
      && c.virtualisation.libvirtd.qemu.runAsRoot
      && c.virtualisation.libvirtd.qemu.package == pkgs.qemu
      && c.services.spice-vdagentd.enable
      && c.ojuny.patch.virt.gdkBackend == "x11"
    );

  # INVENTORY: patch-virtualization.1.5
  light-nix-patch-virtualization-1-5 =
    let
      c = enabled { };
    in
    helpers.check "patch-virtualization.1.5" (
      !(lib.any (user: lib.elem "libvirtd" (user.extraGroups or [ ])) (lib.attrValues c.users.users))
    );

  # INVENTORY: patch-virtualization.1.6
  light-nix-patch-virtualization-1-6 =
    let
      c = enabled { virtualisation.libvirtd.hooks.qemu.demo = lib.mkForce "/etc/libvirt/hooks/demo.sh"; };
    in
    helpers.check "patch-virtualization.1.6" (
      c.virtualisation.libvirtd.hooks.qemu.demo == "/etc/libvirt/hooks/demo.sh"
    );

  # INVENTORY: patch-virtualization.1.7
  light-nix-patch-virtualization-1-7 =
    let
      extra = {
        ojuny.patch.virt.enable = lib.mkForce true;
      };
      first = enabled extra;
      second = enabled extra;
    in
    helpers.check "patch-virtualization.1.7" (
      first.virtualisation.libvirtd.enable == second.virtualisation.libvirtd.enable
      && first.virtualisation.libvirtd.onBoot == second.virtualisation.libvirtd.onBoot
    );
}
