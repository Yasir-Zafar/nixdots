{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    statix
    deadnix
    alejandra
    nixd # settings: lib/nixd.nix
  ];
}
