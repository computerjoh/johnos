# System layer under ~/.codex/config.toml, which Codex must keep writable; a key set there wins.
{pkgs, ...}: {
  environment.systemPackages = [pkgs.codex];

  # Auto mode: the same as --approve-for-me, for every session.
  environment.etc."codex/config.toml".text = ''
    approval_policy = "on-request"
    approvals_reviewer = "auto_review"
    sandbox_mode = "workspace-write"
  '';
}
