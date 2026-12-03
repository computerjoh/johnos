{
  pkgs,
  username,
  ...
}: {
  environment.systemPackages = [pkgs.claude-desktop];

  # Cowork's VM needs /dev/kvm and /dev/vhost-vsock.
  users.users.${username}.extraGroups = ["kvm"];
  boot.kernelModules = ["vhost_vsock"];
}
