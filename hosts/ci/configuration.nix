{
  pkgs,
  username,
  hostname,
  ...
}: {
  imports = [
    ../../modules/boot.nix
    ../../modules/localization.nix
    ../../modules/services/ci-runners.nix
    ../../modules/services/fstrim.nix
  ];

  networking.hostName = hostname;

  # Reachable as <hostname>.local for nixos-rebuild --target-host.
  services.avahi = {
    enable = true;
    publish = {
      enable = true;
      addresses = true;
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

  # Deploys only what's pushed to GitHub; ci2 inherits this via its import.
  system.autoUpgrade = {
    enable = true;
    flake = "github:computerjoh/johnos#${hostname}";
    dates = "03:00";
    randomizedDelaySec = "30min";
    persistent = true;
    # Picks up new kernels; reboots only when the kernel or initrd changed.
    allowReboot = true;
    rebootWindow = {
      lower = "03:00";
      upper = "05:00";
    };
  };

  nix.settings.trusted-users = [username];
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  environment.systemPackages = with pkgs; [git gh htop];

  system.stateVersion = "26.05";
}
