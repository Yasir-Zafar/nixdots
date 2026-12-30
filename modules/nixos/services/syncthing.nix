{
  config,
  my,
  pkgs,
  ...
}: {
  services.syncthing = {
    enable = true;
    inherit (my) user;
    dataDir = my.home;
    configDir = "${my.home}/.config/syncthing";
    openDefaultPorts = true;
  };

  # files the phone deletes or replaces stay in <folder>/.stversions for 30 days. Folders and
  # devices live in the gui: declaring them here would put the device ids in a public repo
  systemd.services.syncthing-versioning = {
    description = "Turn on file versioning for every Syncthing folder";
    wantedBy = ["multi-user.target"];
    after = ["syncthing.service"];
    requires = ["syncthing.service"];
    path = [config.services.syncthing.package pkgs.coreutils];
    serviceConfig = {
      Type = "oneshot";
      User = my.user;
    };
    script = ''
      cfg() { syncthing cli --home=${config.services.syncthing.configDir} config "$@"; }
      for _ in $(seq 30); do
        cfg folders list >/dev/null 2>&1 && break
        sleep 2
      done
      folders=$(cfg folders list)
      for id in $folders; do
        # one already set up in the gui is left alone
        [ -z "$(cfg folders "$id" versioning type get)" ] || continue
        cfg folders "$id" versioning params set cleanoutDays 30
        cfg folders "$id" versioning type set trashcan
      done
    '';
  };
}
