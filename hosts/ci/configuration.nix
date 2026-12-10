{
  pkgs,
  username,
  ...
}: {
  imports = [
    ../../modules/services/ci-runners.nix
    ../../modules/services/campbuild-dispatch.nix
  ];

  # Reachable as <hostname>.local for nixos-rebuild --target-host.
  services.avahi = {
    enable = true;
    settings.publish = {
      disable-publishing = false;
      publish-addresses = true;
    };
  };

  users.users.${username} = {
    isNormalUser = true;
    extraGroups = ["wheel"];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAID9lhJ7ywUYOCV2eJUd6zC99TdcKeVYvs1Sb3XX70056 john@korhel.net"
    ];
  };
  security.sudo.wheelNeedsPassword = false;

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  # Also set "restore on AC power loss" in the BIOS.
  systemd.sleep.settings.Sleep = {
    AllowSuspend = "no";
    AllowHibernation = "no";
  };

  # Runner memory caps exceed RAM and there's no disk swap; without this the
  # OOM killer can take out incusd or sshd instead of a job.
  zramSwap = {
    enable = true;
    memoryPercent = 25;
  };

  system.autoUpgrade = {
    dates = "03:00";
    # Picks up new kernels; reboots only when the kernel or initrd changed.
    allowReboot = true;
    rebootWindow = {
      lower = "03:00";
      upper = "05:00";
    };
  };

  nix.settings.trusted-users = [username];
  nix.gc = {
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  environment.systemPackages = with pkgs; [git gh htop];

  system.stateVersion = "26.05";
}
