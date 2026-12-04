{
  boot = {
    loader = {
      systemd-boot = {
        enable = true;
        configurationLimit = 10;
      };
      efi.canTouchEfiVariables = true;
      timeout = 5;
    };
    # AMD chipset watchdog; systemd arms it on reboot and it stalls shutdown.
    blacklistedKernelModules = ["sp5100_tco"];
  };
}
