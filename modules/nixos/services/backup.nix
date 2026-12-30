# nightly restic backup of what can't be re-downloaded (same folders as my Pika set, plus Notes).
# The repo is on this same disk for now: it brings back deleted or overwritten files, not a dead
# ssd. For that, point `repository` at an external drive or a remote, and keep a copy of the
# password somewhere else (sudo cat /var/lib/restic/password).
#   sudo restic-home snapshots | sudo restic-home restore latest --target /tmp/restore --include <path>
{
  my,
  pkgs,
  ...
}: {
  services.restic.backups.home = {
    initialize = true;
    repository = "/var/lib/restic/home";
    passwordFile = "/var/lib/restic/password";
    # made on the first run, so it never goes through the repo or the nix store
    backupPrepareCommand = ''
      #!${pkgs.runtimeShell}
      set -eu
      umask 077
      mkdir -p /var/lib/restic
      if [ ! -s /var/lib/restic/password ]; then
        head -c 32 /dev/urandom | base64 > /var/lib/restic/password
      fi
    '';

    paths = map (p: "${my.home}/${p}") [
      "Documents"
      "Notes"
      "Projects"
      "dots" # docs/ is not in git, so this is its only copy
      ".ssh"
      ".config/sops/age/keys.txt"
      ".config/zen"
      ".local/state/emacs"
      ".local/state/noctalia/settings.toml"
    ];
    exclude = [
      "${my.home}/Documents/Backup" # Pika's own backup
      "node_modules"
      ".venv"
      "target"
      ".direnv"
    ];
    extraBackupArgs = ["--exclude-caches"];

    timerConfig = {
      OnCalendar = "daily";
      Persistent = true; # catch up after the laptop was off
      RandomizedDelaySec = "30m";
    };
    pruneOpts = ["--keep-daily 7" "--keep-weekly 4" "--keep-monthly 6"];
  };

  systemd.services.restic-backups-home = {
    unitConfig.ConditionACPower = true;
    serviceConfig = {
      Nice = 19;
      IOSchedulingClass = "idle";
    };
  };
}
