# Starts campbuild's timed GitHub workflows from here, because GitHub's own
# `schedule` trigger starts runs hours late or drops them (a 09:00 UTC cron
# ran at 23:57; a 30-minute cron never ran in 12 hours). See campbuild's
# docs/research/2026-12-09-staging-release-trigger.md.
#
# The token is a fine-grained GitHub token for the campbuild repo only, with
# Actions: Read and write. Put it on the box once (never in this repo):
#   sudo install -D -m 600 /dev/stdin /var/lib/campbuild-dispatch/token
# A missed run (box off, reboot window) runs at the next boot (Persistent).
{pkgs, ...}: let
  repo = "computerjoh/campbuild";
  dispatch = name: workflow: inputs:
    pkgs.writeShellScript "campbuild-${name}" ''
      set -euo pipefail
      token=$(cat "$CREDENTIALS_DIRECTORY/token")
      ${pkgs.curl}/bin/curl -fsS -X POST \
        -H "Authorization: Bearer $token" \
        -H "Accept: application/vnd.github+json" \
        "https://api.github.com/repos/${repo}/actions/workflows/${workflow}/dispatches" \
        -d ${pkgs.lib.escapeShellArg (builtins.toJSON {
        ref = "main";
        inherit inputs;
      })}
      echo "dispatched ${workflow}"
    '';
  job = name: workflow: inputs: calendar: {
    services."campbuild-${name}" = {
      description = "Dispatch campbuild's ${workflow}";
      after = ["network-online.target"];
      wants = ["network-online.target"];
      serviceConfig = {
        Type = "oneshot";
        DynamicUser = true;
        LoadCredential = "token:/var/lib/campbuild-dispatch/token";
        ExecStart = dispatch name workflow inputs;
        # A brief network or GitHub error shouldn't lose the day's run.
        Restart = "on-failure";
        RestartSec = "5min";
      };
      startLimitIntervalSec = 3600;
      startLimitBurst = 6;
    };
    timers."campbuild-${name}" = {
      wantedBy = ["timers.target"];
      timerConfig = {
        OnCalendar = calendar;
        Persistent = true;
      };
    };
  };
  backup = job "backup" "backup.yml" {} "*-*-* 09:00:00 UTC";
  # 6 or 7 AM in the camp's zone: re-seed the staging demo and run its daily
  # jobs (preview.yml's `morning` input).
  morning = job "morning" "preview.yml" {morning = "true";} "*-*-* 13:00:00 UTC";
in {
  systemd = pkgs.lib.recursiveUpdate backup morning;
}
