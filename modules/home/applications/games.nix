# launchers, emulators, games (system side: nixos/gaming)
{
  pkgs,
  inputs,
  ...
}: {
  home.packages = with pkgs; [
    # one library for every launcher (Sources)
    lutris
    heroic

    # windows games outside steam, a prefix per game; no upstream 'unsupported' popup;
    # cabextract so font dependencies (arial etc.) can unpack. patool on real unrar: its
    # unar -> gnustep-base fails to build (2026-12), drop the bottles-unwrapped line then
    (bottles.override {
      bottles-unwrapped = bottles-unwrapped.override {
        python3Packages = python3Packages.overrideScope (_: pp: {
          patool = pp.patool.override {unar = unrar;};
        });
      };
      removeWarningPopup = true;
      extraPkgs = p: [p.cabextract];
    })
    prismlauncher

    # lan games with friends on radmin; `radmin-vpn-linux`
    inputs.radmin-vpn-linux.packages.${pkgs.stdenv.hostPlatform.system}.default

    dolphin-emu

    # Limbus Company bot; run it from the bspwm (X11) session (desktop/bspwm.nix)
    charge-grinder

    gnome-mahjongg
    gnome-chess
    gnome-2048
    gnome-mines
    gnome-sudoku
    aisleriot
  ];
}
