{
  description = "rust project";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # the toolchain; flake.lock pins its exact version, `nix flake update fenix` moves it
    fenix = {
      url = "github:nix-community/fenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    fenix,
    ...
  }: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
    # nightly: fenix.packages.${system}.complete
    toolchain = fenix.packages.${system}.stable.withComponents [
      "cargo"
      "clippy"
      "rust-analyzer"
      "rust-src"
      "rustc"
      "rustfmt"
    ];
  in {
    devShells.${system}.default = pkgs.mkShell {
      packages = [toolchain pkgs.bacon pkgs.pkg-config];
      # native deps (openssl etc.) go here instead of a global PKG_CONFIG_PATH
      buildInputs = [pkgs.openssl];
    };
  };
}
