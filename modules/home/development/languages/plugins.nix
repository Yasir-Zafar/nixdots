{pkgs, ...}: {
  home = {
    packages = with pkgs; [
      markdownlint-cli2
      vale
      # hadolint # language-docker fails on ghc 9.12 (time <1.14 bound), back once nixpkgs fixes it
    ];
  };
}
