name: FIDO2 hardware
id: patch-fido2
description: Wires FIDO2/U2F security keys into the login, greetd, sudo and polkit-1 PAM services and creates a dankshell-u2f service for the DMS lock screen, installs pam_u2f, libfido2, pamtester and the ojuny-fido2 enroll, verify, remove and backup helper; options cover PAM control and per-service switches.
dependencies:
version: 2
