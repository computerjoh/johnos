{
  services.navidrome = {
    enable = true;
    settings = {
      Address = "0.0.0.0";
      MusicFolder = "/srv/music";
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
