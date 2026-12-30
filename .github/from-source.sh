#!/usr/bin/env bash
# names of everything the system and home would have to build here, one per line (dry run)
set -euo pipefail
out=$(nix build --dry-run --no-link \
  ./nix#nixosConfigurations.mntbnd.config.system.build.toplevel \
  ./hm#homeConfigurations.boi.activationPackage 2>&1) || {
  echo "$out" >&2
  exit 1
}
sed -nE 's|^ +/nix/store/[a-z0-9]{32}-(.*)\.drv$|\1|p' <<<"$out" | sort -u
