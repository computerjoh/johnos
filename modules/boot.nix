{pkgs, ...}: {
  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
      timeout = 5;
    };
    kernelPackages = pkgs.linuxPackages_latest;
    # AMD chipset watchdog; systemd arms it on reboot and it stalls shutdown.
    blacklistedKernelModules = ["sp5100_tco"];
  };

  systemd.settings.Manager.DefaultTimeoutStopSec = "10s";
}
