{
  imports = [
    # hardware-configuration.nix is per machine: hosts/mntbnd/ imports it
    ./intel-graphics.nix
    ./swap.nix
    ./mountain.nix
  ];

  hardware = {
    enableRedistributableFirmware = true;
    enableAllFirmware = true;
    cpu.intel.updateMicrocode = true;
  };

  # the Intel TCO hardware watchdog only produces "watchdog did not stop!" at shutdown
  boot.blacklistedKernelModules = ["iTCO_wdt"];

  services = {
    fwupd.enable = true; # vendor firmware via LVFS: fwupdmgr refresh && fwupdmgr get-updates

    fstrim.enable = true;

    # warns on the desktop when the ssd reports problems
    smartd = {
      enable = true;
      notifications.systembus-notify.enable = true;
    };
  };
}
