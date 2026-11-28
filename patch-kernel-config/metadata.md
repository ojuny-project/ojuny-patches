name: Kernel parameters
id: patch-kernel-config
description: Validates extra kernel command-line parameters against an allowed character pattern, warns when init, root, or resume parameters are present, appends accepted parameters to boot.kernelParams, and exports the assembled command line through /etc/ojuny/kernel-params and system.build.ojunyKernelCommandLine.
dependencies:
version: 1
