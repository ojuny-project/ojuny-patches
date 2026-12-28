name: FIDO2 hardware
id: patch-fido2
tags: security, hardware
description: Wires FIDO2/U2F security keys into the login, greetd, sudo and polkit-1 PAM services and creates a dankshell-u2f service for the DMS lock screen, installs pam_u2f, libfido2, pamtester and the ojuny-fido2 enroll, verify, remove and backup helper; options cover PAM control and per-service switches.
dependencies:
version: 2

# FIDO2 hardware

Enabling this patch wires PAM to `pam_u2f` so a FIDO2 or U2F security key can
authenticate at login, at the greetd greeter, for sudo, for polkit-1 and on the
DMS lock screen. It installs the `ojuny-fido2` helper for enrollment, listing,
verification, removal and backup, and creates a runtime credential file that the
PAM module reads. The patch is off by default, and sudo and polkit wiring are
off by default even when it is on. The main tradeoff is that enrolled keys live
in a runtime file under `/etc`, not in the Nix configuration, so keys are added
by hand as root and a rebuild alone never enrolls anything. With
`control = "required"` a missing or broken key can lock you out, which is why
the default is `sufficient` and the password fallback stays available.

## What this patch installs

- `ojuny-fido2`, a root helper with `status`, `list`, `enroll [USER]`,
  `verify [SERVICE] [USER]`, `remove USER INDEX` and `backup [DESTINATION]`.
- `pam_u2f`, `libfido2` and `pamtester` system packages.
- `services.udev.packages = [ pkgs.libfido2 ]` for device access rules.
- tmpfiles entries that create the credential directory with mode 0755 and the
  credential file with mode 0644, both owned by root.
- PAM u2f settings for control, auth file, origin, app id and the touch cue.
- `u2fAuth` on the `login`, `greetd`, `sudo` and `polkit-1` PAM services as each
  switch allows.
- The `/etc/pam.d/dankshell-u2f` service: `pam_u2f` as a required auth module
  with the configured arguments, `pam_permit` for account and session, and
  `pam_deny` for password.
- `desktop.ojuny.dux.settings.enableU2f` forced true and `u2fMode` set to `or`
  or `and` when the lock screen switch is on.
- A warning in the build output when `control` is `required`.

## Options

- `ojuny.patch.fido2.enable` (false): the master switch.
- `ojuny.patch.fido2.authFile` (`"/etc/fido2/fido2"`): the runtime key mapping
  file. It must be absolute and must name a file.
- `ojuny.patch.fido2.origin` and `ojuny.patch.fido2.appid`
  (`"pam://ojuny"`): the relying-party values shared by enrollment and PAM.
- `ojuny.patch.fido2.control` (`"sufficient"`): `sufficient` keeps the password
  fallback, `required` makes the key mandatory for login, greetd, sudo and
  polkit.
- `ojuny.patch.fido2.cue` (true): ask `pam_u2f` to print the touch prompt.
- `ojuny.patch.fido2.services.login` (true) and
  `ojuny.patch.fido2.services.greetd` (true): wire those PAM services.
- `ojuny.patch.fido2.services.sudo` and `ojuny.patch.fido2.services.polkit`
  (both false): wire sudo and polkit-1 when turned on.
- `ojuny.patch.fido2.services.lock` (true): create the `dankshell-u2f` PAM
  service and the corresponding DMS settings.

## Requirements

- A FIDO2 or U2F security key that `fido2-token -L` can see.
- Root access for `enroll`, `remove` and `backup`; enrollment also needs a touch
  on the key.
- greetd for the greeter switch; DMS for the lock screen switch.
- At least one service switch on, and a non-empty origin and app id, both
  enforced by assertions.
- A root shell or password-capable TTY and a backup of the auth file when
  `control` is `required`.
- No unfree packages and no extra flake input.

## Removal

1. Turn the patch off and rebuild.
2. Run `ojuny-patches remove patch-fido2`.
3. Rebuild again.

## Upstream

- `pam_u2f` and `libfido2` (including `fido2-token` and `pamu2fcfg`).
- Linux-PAM, which provides `pam_permit` and `pam_deny`.
- `pamtester` for the `verify` command.
- DMS (`dankshell`) for the lock screen settings and the `dankshell-u2f` name.
