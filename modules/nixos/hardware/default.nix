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

  # enableAllFirmware pulls facetimehd-calibration, whose unrar-wrapper -> unar ->
  # gnustep-base chain fails to build (2026-12); real unrar extracts the same
  # fixed-output firmware. Drop this once gnustep-base builds again.
  nixpkgs.overlays = [
    (final: prev: {
      facetimehd-calibration = prev.facetimehd-calibration.override {unrar-wrapper = final.unrar;};
    })
  ];

  # the Intel TCO hardware watchdog only produces "watchdog did not stop!" at shutdown
  boot.blacklistedKernelModules = ["iTCO_wdt"];

  services.fwupd.enable = true; # vendor firmware via LVFS: fwupdmgr refresh && fwupdmgr get-updates

  services.fstrim.enable = true;
}
