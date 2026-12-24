{pkgs, ...}: {
  # KRDP is enabled and given a login in System Settings → Remote Desktop.
  environment.systemPackages = [pkgs.kdePackages.krdp];

  services.tailscale = {
    enable = true;
    openFirewall = true;
    # Tailscale SSH: tailnet devices log in with their Tailscale identity, no keys.
    extraSetFlags = ["--ssh"];
  };

  # Echoes typing locally, which hides Wi-Fi jitter when connecting from the Mac.
  programs.mosh = {
    enable = true;
    openFirewall = false; # opened on the tailnet only, below
  };

  # Pair Moonlight at https://localhost:47990.
  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true; # KMS capture on Wayland
  };

  # Session-wide MangoHud's Vulkan layer segfaults Sunshine's encoder probe.
  systemd.user.services.sunshine.environment = {
    DISABLE_MANGOHUD = "1";
    MANGOHUD = "0";
  };

  # RDP, Sunshine and mosh only over the tailnet; the web UI (47990) stays local.
  networking.firewall.interfaces.tailscale0 = {
    allowedTCPPorts = [3389 47984 47989 48010];
    allowedUDPPortRanges = [
      {
        from = 47998;
        to = 48010;
      }
      {
        from = 60000;
        to = 61000;
      }
    ];
  };
}
