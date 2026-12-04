{pkgs, ...}: {
  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
    dockerSocket.enable = true;
    defaultNetwork.settings.dns_enabled = true;
  };
  virtualisation.containers.containersConf.settings.engine.compose_warning_logs = false;

  # `podman compose` hands off to docker-compose, which supports the `up --wait` campbuild's scripts use.
  environment.systemPackages = [pkgs.docker-compose];
}
