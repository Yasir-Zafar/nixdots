# files, thumbnails, monitoring, system helpers
{
  lib,
  pkgs,
  ...
}: {
  home.packages = with pkgs; [
    nautilus
    loupe
    ffmpegthumbnailer
    gnome-epub-thumbnailer
    # font thumbnails + font viewer
    gnome-font-viewer

    # viewers next to loupe (images, gifs) and showtime/mpv (video)
    imv # fast keyboard image viewer, plays gifs; `imv dir/` for a folder
    chafa # images, gifs and video frames right in the terminal: `chafa pic.gif`
    mediainfo # codecs, bitrate, resolution, tracks of any media file
    imagemagick # `magick in.png -resize 50% out.jpg`, `identify`

    resources # system monitor (Ctrl+Shift+Escape)
    # packet # Quick Share with the phone; its bluetooth library doesn't compile with rust 1.100 (2026-12-30)
    metadata-cleaner # strip gps/author/exif before sending photos and documents
    warehouse # flatpak manager
    powertop
    pika-backup # borg backups of home to an external drive

    newsflash
    # gdm-settings # only useful with the gdm greeter (modules/nixos/desktop/greeters/gdm.nix)
    impression
    theclicker
    way-clicker # gui autoclicker; open it once, then Mod+X starts/stops
  ];

  # dotool daemon owns the virtual mouse (uinput group); way-clicker uses it
  systemd.user.services.dotoold = {
    Unit.Description = "dotool daemon (way-clicker)";
    Service = {
      ExecStart = "${pkgs.dotool}/bin/dotoold";
      Environment = ["PATH=${lib.makeBinPath [pkgs.coreutils pkgs.procps]}"]; # mkfifo, rm, pkill
    };
    Install.WantedBy = ["default.target"];
  };

  # age out thumbnails nobody looked at in 30 days (systemd-tmpfiles-clean, daily)
  systemd.user.tmpfiles.rules = [
    "e %h/.cache/thumbnails - - - 30d"
  ];

  programs.btop = {
    enable = true;
    settings = {
      color_theme = "gruvbox_material_dark"; # btop's own theme, not stylix
      theme_background = true;
      truecolor = true;
      rounded_corners = true;
      update_ms = 2000;
    };
  };
}
