# entry point for `nx pkgs bump` (nix-update can't read a flake that lives in a subfolder);
# <nixpkgs> is the system's pinned one (nixos/nix.nix)
_:
import <nixpkgs> {
  config.allowUnfree = true;
  overlays = [(import ./.)];
}
