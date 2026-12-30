# downloading, torrents, sharing, vpn
{
  config,
  pkgs,
  ...
}: {
  home.packages = with pkgs; [
    parabolic
    qbittorrent
    nicotine-plus
    # its pname doesn't match its project name, which nixpkgs' new python metadata
    # check fails the build on (2026-12); the app itself is fine. Drop once fixed
    (proton-vpn.overrideAttrs {dontCheckPythonMetadata = true;})
  ];

  programs.aria2 = {
    enable = true;
    settings = {
      dir = config.xdg.userDirs.download;
      continue = true; # resume a half-done file instead of starting over
      # several connections per file: beats servers that cap speed per connection
      max-connection-per-server = 16;
      split = 16;
      min-split-size = "1M";
      file-allocation = "falloc"; # instant on ext4/btrfs
      max-tries = 10;
      retry-wait = 5;
    };
  };

  programs.yt-dlp = {
    enable = true;
    settings = {
      paths = "${config.xdg.userDirs.videos}/yt-dlp";
      output = "%(title)s [%(id)s].%(ext)s";
      concurrent-fragments = 4; # youtube/hls come in fragments: fetch 4 at a time
      embed-metadata = true;
      embed-chapters = true;
      embed-thumbnail = true;
      embed-subs = true;
      sub-langs = "en.*";
      no-mtime = true; # file date = when I downloaded it
    };
  };
}
