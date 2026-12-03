# Incus host for campbuild's GitHub Actions runners; the containers are
# created by campbuild's scripts/ci/runner.sh.
{username, ...}: {
  virtualisation.incus = {
    enable = true;
    preseed = {
      networks = [
        {
          name = "incusbr0";
          type = "bridge";
          config = {
            "ipv4.address" = "10.0.100.1/24";
            "ipv4.nat" = "true";
            "ipv6.address" = "none";
          };
        }
      ];
      storage_pools = [
        {
          name = "default";
          driver = "dir";
        }
      ];
      profiles = [
        {
          name = "default";
          devices = {
            eth0 = {
              name = "eth0";
              network = "incusbr0";
              type = "nic";
            };
            root = {
              path = "/";
              pool = "default";
              type = "disk";
            };
          };
        }
      ];
    };
  };

  networking = {
    # Incus on NixOS requires nftables.
    nftables.enable = true;
    # Containers need DHCP/DNS from the bridge.
    firewall.trustedInterfaces = ["incusbr0"];
  };

  users.users.${username}.extraGroups = ["incus-admin"];
}
