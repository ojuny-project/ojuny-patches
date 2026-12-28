name: Printing and Scanning
id: patch-print-scan
tags: hardware, apps
description: Enables CUPS printing with gutenprint and hplip drivers, Avahi and nssmdns4 network discovery, optional cups-browsed legacy browsing, and optional SANE scanning with simple-scan and sane-airscan, grouped into printing, discovery and scanning options.
dependencies:
version: 1

# Printing and Scanning

Enabling the Printing and Scanning patch turns on CUPS with the Gutenprint and
HPLIP drivers and, by default, Avahi with nssmdns4 so network printers are
discovered. SANE scanning is a separate switch and stays off until it is turned
on, at which point a graphical scanner application and the sane-airscan backend
are added. The patch is off by default. The main tradeoff is that CUPS listens
on localhost by default, so the firewall options open nothing unless the
listener is changed, and the legacy cups-browsed service is off because modern
driverless IPP printers do not need it.

## What this patch installs

- `services.printing.enable = true` when printing is enabled, with
  `services.printing.drivers` defaulting to `pkgs.gutenprint` and `pkgs.hplip`.
- `services.printing.openFirewall` from the printing option, default false.
- `services.printing.browsed.enable`, true only when printing, legacy browsing,
  and network discovery are all enabled; otherwise it is forced to false.
- `services.avahi.enable` and `services.avahi.nssmdns4`, both true when the
  patch is enabled, network discovery is on, and printing or scanning is on.
- `hardware.sane.enable`, `hardware.sane.extraBackends`, and
  `hardware.sane.openFirewall` when scanning is enabled, with
  `hardware.sane.extraBackends` defaulting to `pkgs.sane-airscan`.
- `environment.systemPackages` with the scanner application, default
  `pkgs.simple-scan`, when scanning is enabled.
- No printing or scanning application is added for the printing side; CUPS
  provides the service and the drivers only.

## Options

- `ojuny.patch.print-scan.enable`: master switch, off by default.
- `ojuny.patch.print-scan.networkDiscovery`: enable Avahi and nssmdns4 for
  network printer and scanner discovery, default true.
- `ojuny.patch.print-scan.printing.enable`: enable CUPS printing, default true.
- `ojuny.patch.print-scan.printing.drivers`: extra CUPS drivers, defaulting to
  Gutenprint and HPLIP. Driverless IPP Everywhere printers need no entry.
- `ojuny.patch.print-scan.printing.browsed`: enable cups-browsed for legacy CUPS
  browse protocols, default false; it requires network discovery.
- `ojuny.patch.print-scan.printing.openFirewall`: open the CUPS listen ports,
  default false. With the default localhost listener it opens nothing.
- `ojuny.patch.print-scan.scanning.enable`: enable SANE scanning and install a
  scanner application, default false.
- `ojuny.patch.print-scan.scanning.app`: graphical scanner application, default
  `pkgs.simple-scan`.
- `ojuny.patch.print-scan.scanning.extraBackends`: extra SANE backends, default
  `[ pkgs.sane-airscan ]`; sane-airscan covers eSCL and AirScan devices.
- `ojuny.patch.print-scan.scanning.openFirewall`: open SANE discovery ports for
  protocols such as Canon BJNP, default false.

## Requirements

- No extra hardware, flake inputs, or core services beyond a standard Ojuny
  system.
- Network discovery opens mDNS traffic; Avahi and nssmdns4 must be allowed on
  the network for automatic printer and scanner detection.
- Legacy browsing requires both printing and network discovery to be enabled;
  the option is forced off otherwise.
- Firewall options are off by default, so remote access to CUPS or SANE needs
  them or host firewall rules.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-print-scan`.
3. Rebuild again.

## Upstream

- CUPS, through `services.printing`, including the cups-browsed service.
- Gutenprint and HPLIP, through the nixpkgs attributes `gutenprint` and `hplip`.
- Avahi and nss-mdns, through `services.avahi` and `services.avahi.nssmdns4`.
- SANE, through `hardware.sane`.
- simple-scan and sane-airscan, through the nixpkgs attributes `simple-scan`
  and `sane-airscan`.
