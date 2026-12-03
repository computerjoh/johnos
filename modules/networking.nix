{hostname, ...}: {
  networking.hostName = hostname;
  networking.networkmanager.enable = true;
  virtualisation.docker.enable = true;
  # mDNS, so LAN machines resolve as <host>.local (e.g. john.local).
  services.avahi = {
    enable = true;
    nssmdns4 = true;
  };
}
