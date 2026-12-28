name: Advanced hardware tools
id: patch-advanced-hardware-tools
tags: hardware, system
description: Optionally sets the CPU frequency governor and energy performance preference, ASUS ProArt or Dell XPS touchpad haptics, or thermald/fancontrol thermal control. Option groups cover CPU, haptics, and fan.
dependencies:
version: 1

# Advanced hardware tools

Enabling this patch adds three independent hardware controls: CPU frequency
scaling, touchpad haptics for two laptop models, and thermal or fan control.
The patch is off by default, and each of the three groups has its own switch
that is also off. Auto detection reads the facter report, so the haptics switch
appears only when a supported touchpad is detected or selected explicitly with
a Dell package set; the thermal switch is shown whenever the patch is on. CPU
scaling takes exclusive ownership of the frequency policy, which conflicts with
the common power daemons, and a hand-written fan curve can overheat hardware
when the values are wrong.

## What this patch installs

- CPU scaling: writes `powerManagement.cpuFreqGovernor`, and creates the
  `ojuny-cpu-epp` oneshot systemd service that writes the energy performance
  preference to every writable cpufreq policy.
- ASUS ProArt P14 haptics: appends an i2c pressurepad quirk to
  `/etc/libinput/local-overrides.quirks`, matched by vendor `0x093A`, product
  `0x4F02`, and DMI product `H7407BA`.
- Dell XPS haptics: writes `/etc/ojuny-dell-haptic.conf` with the selected
  `INTENSITY`, creates `/var/lib/ojuny-haptics/.config/omarchy` through
  tmpfiles, adds two udev rules that keep the touchpad devices powered, and
  runs the `ojuny-haptics` systemd service from the package you supply.
- Thermal control: enables `services.thermald` with the CPUID check pass-through
  and a generated `ojuny-thermald-gate` script as `ExecCondition`, or enables
  `hardware.fancontrol` with your configuration.
- No packages are installed by the patch itself; haptics on Dell XPS uses the
  package set in `haptics.package`, and thermald and fancontrol come from
  nixpkgs.

## Options

- `ojuny.patch.advanced-hardware-tools.enable`: master switch, default `false`.
- `ojuny.patch.advanced-hardware-tools.cpu.enable`: CPU scaling switch, default
  `false`. `.cpu.governor` defaults to `schedutil`; `kernel` leaves the NixOS
  governor unset. `.cpu.epp` defaults to `default`, which disables the
  preference writer.
- `ojuny.patch.advanced-hardware-tools.haptics.device`: `auto`, `dell-xps`,
  `asus-proart-p14`, or `none`, default `auto`. `auto` matches the product
  string against `xps` and `h7407ba`.
- `ojuny.patch.advanced-hardware-tools.haptics.package`: nullable package for
  the Dell daemon, default `null`. `.haptics.strength` is `low`, `mid`, or
  `high`, default `mid`, written as 10, 50, or 100.
- `ojuny.patch.advanced-hardware-tools.haptics.enable`: haptics switch, default
  `false`. `.haptics.detected` and `.haptics.ready` are read-only computed
  values shown in the GUI.
- `ojuny.patch.advanced-hardware-tools.fan.enable`: thermal control switch,
  default `false`. `.fan.mode` is `thermald` or `fancontrol`, default
  `thermald`. `.fan.ignoreCpuidCheck` defaults to `false` and passes through to
  thermald. `.fan.fancontrolConfig` defaults to an empty string and is required
  in fancontrol mode. `.fan.detected` is a read-only computed value.

## Requirements

- The module reads `config.hardware.facter.report` during evaluation, so the
  facter report option must exist. Auto detection and the thermal check depend
  on that report.
- CPU scaling conflicts with `services.power-profiles-daemon`,
  `services.auto-cpufreq`, and `services.tlp`; enabling any of them together
  with CPU scaling fails the assertion.
- Haptics supports only ASUS ProArt P14 units whose DMI product contains
  `H7407BA`, and Dell XPS units whose product string contains `xps`. The Dell
  path requires a package that provides
  `bin/dell-xps-touchpad-haptics-daemon`, because the vendor daemon is not
  vendored by this patch.
- `thermald` mode is allowed when facter reports an Intel CPU, or when no facter
  report is available and the runtime gate decides; a non-Intel CPU in a
  non-empty report fails the assertion. The runtime gate also requires a battery
  whose power supply scope is not `Device`.
- `fancontrol` mode requires a complete fan curve; wrong values can overheat or
  damage hardware.
- No patch dependencies, extra flake inputs, or unfree packages beyond a
  standard Ojuny system.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-advanced-hardware-tools`.
3. Rebuild again.

## Upstream

- NixOS options `powerManagement.cpuFreqGovernor`, `services.thermald`,
  `hardware.fancontrol`, and `hardware.facter`.
- `thermald`, `fancontrol`, `gnugrep`, and `coreutils` from nixpkgs.
- libinput touchpad quirks for the ASUS ProArt P14.
- Dell XPS haptics daemon, supplied by the user rather than the patch.
