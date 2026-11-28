#!/usr/bin/env bash
set -euo pipefail

module="${1:?usage: virtualization-backend.sh <patch-virtualization.nix>}"

if grep -q 'environment.variables.GDK_BACKEND' "$module"; then
  printf 'FAIL: the GDK backend must not be a session-wide variable\n' >&2
  exit 1
fi

grep -q 'wrapProgram $out/bin/virt-manager --set GDK_BACKEND' "$module" ||
  {
    printf 'FAIL: virt-manager needs a scoped GDK_BACKEND wrapper\n' >&2
    exit 1
  }
