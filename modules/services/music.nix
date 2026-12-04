{
  services.navidrome = {
    enable = true;
    user = "navidrome";
    group = "navidrome";
    settings = {
      Address = "0.0.0.0";
      Port = 4533;
      MusicFolder = "/srv/music";
      DataFolder = "/var/lib/navidrome";
      EnableInsightsCollector = false;
    };
  };

  # Like Sunshine and RDP, reachable only over the tailnet.
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [4533];

  users.groups.media = {};
  users.users.navidrome.extraGroups = ["media"];

  systemd.tmpfiles.rules = [
    "d /srv/music 2775 root media - -"
    "d /srv/music/incoming 2775 root media - -"
  ];
}
