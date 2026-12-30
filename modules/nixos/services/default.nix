{
  imports = [
    ./networking.nix
    ./bluetooth.nix
    ./audio.nix
    ./environment.nix
    ./power.nix
    ./compat.nix
    ./syncthing.nix
    ./kdeconnect.nix
    ./backup.nix
    # ./waydroid.nix # off for now; module kept
  ];
}
