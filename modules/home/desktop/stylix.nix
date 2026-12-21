{pkgs, ...}: {
  stylix = {
    enable = true;
    # adopt gradually: only the targets listed below are themed
    autoEnable = false;
    # I track HM master, which moves to the next release before stylix master does
    enableReleaseChecks = false;
    polarity = "dark";
    base16Scheme = "${pkgs.base16-schemes}/share/themes/gruvbox-dark-medium.yaml";

    fonts = {
      monospace = {
        package = pkgs.nerd-fonts.jetbrains-mono;
        # the "Mono" variant keeps icons single-width, which terminals want
        name = "JetBrainsMono Nerd Font Mono";
      };
      # same default sans as the system (nix/desktop/fonts.nix), so qt and gtk match
      sansSerif = {
        package = pkgs.inter;
        name = "Inter";
      };
      sizes = {
        terminal = 12;
        applications = 12; # same as gtk.nix
      };
    };

    cursor = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
      size = 24;
    };

    targets = {
      ghostty.enable = true;
      bat.enable = true;
      fzf.enable = true;
      # fish: off, its base16 script rewrote ~25 universal vars per terminal
      fish.enable = false;
      lazygit.enable = true;
      # zellij: off, its built-in gruvbox-dark theme looks better (terminal/workflow.nix)
      zellij.enable = false;
      yazi.enable = true;
      # rofi: off, bspwm.nix has its own noctalia-like theme
      rofi.enable = false;
    };
  };

  # the cursor theme only in ~/.local/share/icons (also written there), not in ~/.icons
  home.pointerCursor.dotIcons.enable = false;
}
