{pkgs, ...}: {
  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
    dockerSocket.enable = true;
    defaultNetwork.settings.dns_enabled = true;
  };

  # `podman compose` hands off to docker-compose, which supports the `up --wait` campbuild's scripts use.
  environment.systemPackages = [pkgs.docker-compose];
}
