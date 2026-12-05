# Bumps flake.lock nightly and pushes it to main only if every host builds,
# ahead of the 03:00/04:00 autoUpgrades that deploy from GitHub.
{
  osConfig,
  pkgs,
  ...
}: let
  johnos-update = pkgs.writeShellApplication {
    name = "johnos-update";
    runtimeInputs = [pkgs.git pkgs.openssh pkgs.coreutils pkgs.gnused osConfig.nix.package];
    text = ''
      dir="''${XDG_STATE_HOME:-$HOME/.local/state}/johnos-update"
      if [ ! -d "$dir/.git" ]; then
        git clone git@github.com:computerjoh/johnos.git "$dir"
      fi
      cd "$dir"
      git fetch origin main
      git reset --hard origin/main
      git clean -fdx

      changes=$(nix flake update 2>&1 | sed -n '/^•/,$p')
      if git diff --quiet flake.lock; then
        echo "flake inputs already current"
        exit 0
      fi
      echo "$changes"

      for host in nixos ci ci2; do
        nix build --no-link ".#nixosConfigurations.$host.config.system.build.toplevel"
      done
      nix flake check

      git commit -m "Update flake inputs" -m "$changes" flake.lock
      git push origin HEAD:main
    '';
  };
in {
  home.packages = [johnos-update];

  systemd.user.services = {
    johnos-update = {
      Unit = {
        Description = "Update johnos flake.lock and push it if all hosts build";
        OnFailure = ["johnos-update-failed.service"];
      };
      Service = {
        Type = "oneshot";
        ExecStart = "${johnos-update}/bin/johnos-update";
      };
    };
    johnos-update-failed = {
      Unit.Description = "Notify that the johnos lock update failed";
      Service = {
        Type = "oneshot";
        ExecStart = "${pkgs.libnotify}/bin/notify-send -u critical 'johnos lock update failed' 'journalctl --user -u johnos-update'";
      };
    };
  };

  systemd.user.timers.johnos-update = {
    Unit.Description = "Nightly johnos flake.lock update";
    Timer = {
      OnCalendar = "01:30";
      RandomizedDelaySec = "10min";
      Persistent = true;
    };
    Install.WantedBy = ["timers.target"];
  };
}
