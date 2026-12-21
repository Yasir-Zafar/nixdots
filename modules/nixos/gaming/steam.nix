{pkgs, ...}: {
  programs = {
    steam = {
      enable = true;

      # Millennium theming, straight from nixpkgs; if a Steam update breaks it, comment this out
      package = pkgs.steamWithMillennium.override {
        extraArgs = "-system-composer";
      };

      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      gamescopeSession.enable = true;

      extraCompatPackages = with pkgs; [
        proton-ge-bin
      ];
    };
  };

  hardware.graphics.enable32Bit = true;
}
