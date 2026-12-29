/*
  @menu
  displayname = "Virtualization";
  icon = "preferences-system-symbolic";
  order = 40;
  description = "libvirt daemon, QEMU settings and virt-manager";
  category = "Patches";
  systems = [ "all" ];
*/

/*
  @snippet
  name = "qemu-hook";
  label = "Add qemu hook";
  snippet = ''
    # @option widget = "text"; label = "%%name%% hook script"; group = "Hooks"; description = "Executable invoked on qemu domain events; installed under /var/lib/libvirt/hooks/qemu.d/.";
    virtualisation.libvirtd.hooks.qemu."%%name%%" = "%%script%%";
  '';
  placeholders.name.label = "Hook name";
  placeholders.name.default = "example";
  placeholders.script.label = "Hook script";
  placeholders.script.default = "/etc/libvirt/hooks/example.sh";
*/

{ self, inputs, ... }:

{

  flake.modules.nixos.patch-virtualization =
    args@{ config, lib, pkgs, ... }:
    {
      options = {
        ojuny.patch.virt.enable = lib.mkEnableOption "the virtualization patch";
      };

      imports = [
        (lib.mkIf (
          config.ojuny.patch.virt.enable && (config.ojuny.patches or true)
        ) (self.modules.nixos.virtualization-backend args))
      ];

      config = {
        # @option widget = "switch"; label = "Virtualization patch"; group = "Patches"; description = "Enable the virtualization patch.";
        ojuny.patch.virt.enable = false;
      };
    };

  flake.modules.nixos.virtualization-backend =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options = {
        ojuny.patch.virt.gdkBackend = lib.mkOption {
          type = lib.types.str;
          default = "x11";
          description = "GTK backend used only for virt-manager. The rest of the session keeps its normal backend.";
        };
      };

      config = {

        # @option widget = "switch"; label = "Libvirt daemon"; group = "Libvirt"; visibleWhen.path = "ojuny.patch.virt.enable"; visibleWhen.equals = true; description = "Manage virtual machines with libvirt. Polkit authorises the local session; the patch does not add users to the libvirtd group.";
        virtualisation.libvirtd.enable = true;

        # @option widget = "dropdown"; label = "Guests on host boot"; group = "Libvirt"; visibleWhen.path = "virtualisation.libvirtd.enable"; visibleWhen.equals = true; choices = [ "start" "ignore" ]; description = "Start formerly running guests, or leave them to their own autostart.";
        virtualisation.libvirtd.onBoot = "start";

        # @option widget = "dropdown"; label = "Guests on host shutdown"; group = "Libvirt"; visibleWhen.path = "virtualisation.libvirtd.enable"; visibleWhen.equals = true; choices = [ "suspend" "shutdown" ]; description = "Suspend guests to save their state, or shut them down over ACPI.";
        virtualisation.libvirtd.onShutdown = "suspend";

        # @option widget = "switch"; label = "TPM emulation"; group = "Libvirt"; visibleWhen.path = "virtualisation.libvirtd.enable"; visibleWhen.equals = true; description = "Emulated TPM 2.0 via swtpm, needed by Windows 11 guests.";
        virtualisation.libvirtd.qemu.swtpm.enable = false;

        # @option widget = "packages"; label = "vhost-user drivers"; group = "Libvirt"; visibleWhen.path = "virtualisation.libvirtd.enable"; visibleWhen.equals = true; description = "Out-of-tree vhost-user drivers, e.g. virtiofsd for virtiofs filesystem shares.";
        virtualisation.libvirtd.qemu.vhostUserPackages = [
          pkgs.virtiofsd
        ];


        # @option widget = "switch"; label = "SPICE USB redirection"; group = "Libvirt"; visibleWhen.path = "virtualisation.libvirtd.enable"; visibleWhen.equals = true; description = "Redirect USB devices into SPICE guests from virt-manager.";
        virtualisation.spiceUSBRedirection.enable = false;

        # @option widget = "switch"; label = "Run QEMU as root"; group = "Libvirt"; visibleWhen.path = "virtualisation.libvirtd.enable"; visibleWhen.equals = true; hidden = true; description = "Run qemu as root instead of the qemu-libvirtd user. Changing this after guests exist can break their file permissions.";
        virtualisation.libvirtd.qemu.runAsRoot = true;

        # @option widget = "package"; label = "QEMU package"; group = "Libvirt"; visibleWhen.path = "virtualisation.libvirtd.enable"; visibleWhen.equals = true; hidden = true; description = "qemu_kvm saves disk space; plain qemu can also emulate foreign architectures.";
        virtualisation.libvirtd.qemu.package = pkgs.qemu;

        # @option widget = "switch"; label = "SPICE guest agent"; group = "Libvirt"; hidden = true; visibleWhen.path = "ojuny.patch.virt.enable"; visibleWhen.equals = true; description = "Agent for SPICE guests; only active when this machine itself runs as a SPICE guest.";
        services.spice-vdagentd.enable = true;

        # @option widget = "switch"; label = "virt-manager"; group = "virt-manager"; visibleWhen.path = "virtualisation.libvirtd.enable"; visibleWhen.equals = true; description = "Graphical manager for libvirt VMs, with its GTK settings.";
        programs.virt-manager.enable = true;
        environment.systemPackages = lib.mkIf config.programs.virt-manager.enable [ pkgs.virt-viewer ];

        # @option widget = "text"; label = "GDK backend"; group = "virt-manager"; visibleWhen.path = "programs.virt-manager.enable"; visibleWhen.equals = true; description = "GTK backend used only for virt-manager. virt-manager needs the x11 backend on Wayland; the rest of the session stays on its normal backend.";
        ojuny.patch.virt.gdkBackend = "x11";

        programs.virt-manager.package = pkgs.virt-manager.overrideAttrs (old: {
          nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.makeWrapper ];
          postFixup = (old.postFixup or "") + ''
            wrapProgram $out/bin/virt-manager --set GDK_BACKEND ${config.ojuny.patch.virt.gdkBackend}
          '';
        });

        /*
          @insert
          name = "qemu-hook";
          group = "Libvirt";
          order = 1000;
        */

      };
    };

}
