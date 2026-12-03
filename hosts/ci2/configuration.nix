# Gaming PC dual-booted with Windows; same CI setup as hosts/ci.
{
  lib,
  pkgs,
  ...
}: let
  # Stops each runner once idle, then reboots into Windows:
  #   ssh john@ci2 sudo to-windows
  toWindows = pkgs.writeShellApplication {
    name = "to-windows";
    runtimeInputs = [pkgs.incus pkgs.gnugrep pkgs.systemd];
    text = ''
      mapfile -t boxes < <(incus list -c n -f csv | grep '^ci2-box-' || true)
      while :; do
        busy=()
        for b in "''${boxes[@]}"; do
          if incus exec "$b" -- pgrep -x Runner.Worker >/dev/null; then
            busy+=("$b")
          else
            incus exec "$b" -- systemctl stop 'actions.runner.*' 2>/dev/null || true
          fi
        done
        [ ''${#busy[@]} -eq 0 ] && break
        echo "waiting for jobs on: ''${busy[*]}"
        sleep 15
      done
      echo "runners stopped; rebooting into Windows"
      systemctl reboot --boot-loader-entry=auto-windows
    '';
  };
in {
  imports = [../ci/configuration.nix];

  boot.loader = {
    # Windows' 200 MB ESP is too small for kernels: the menu lives there,
    # kernels go on the XBOOTLDR partition.
    efi.efiSysMountPoint = "/efi";
    systemd-boot = {
      xbootldrMountPoint = "/boot";
      configurationLimit = 10;
      # Default to Windows, so a reboot keeps the runners offline.
      extraInstallCommands = ''
        ${pkgs.gnused}/bin/sed -i 's/^default .*/default auto-windows/' /efi/loader/loader.conf
      '';
    };
  };

  # Wi-Fi credentials live in /etc/NetworkManager/system-connections.
  networking.networkmanager = {
    enable = true;
    wifi.powersave = false;
  };
  networking.useDHCP = lib.mkDefault false;

  environment.systemPackages = [toWindows];
}
