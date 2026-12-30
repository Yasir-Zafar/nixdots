{
  services = {
    tuned = {
      enable = true;
      settings.daemon = true;
      # off: a polling loop tuned's own docs call resource-hungry; profiles work without it
      settings.dynamic_tuning = false;
      ppdSupport = true;

      ppdSettings = {
        main = {
          battery_detection = true;
        };
      };
    };

    # thermald: adaptive mode with HP's DPTF limits, next to tuned (trial since 2026-11-05)
    thermald.enable = true;

    upower.enable = true;
    power-profiles-daemon.enable = false;

    # lid: suspend unless docked; then mango moves to the external screen. On battery it also
    # hibernates after a while (HibernateDelaySec below)
    logind.settings.Login = {
      HandleLidSwitch = "suspend-then-hibernate";
      HandleLidSwitchExternalPower = "suspend";
      HandleLidSwitchDocked = "ignore";
    };
  };

  # suspend-then-hibernate (lid, noctalia's idle suspend): how long it stays suspended before
  # hibernating to the swapfile, on battery only
  systemd.sleep.settings.Sleep = {
    HibernateDelaySec = "2h";
    HibernateOnACPower = false;
  };
}
