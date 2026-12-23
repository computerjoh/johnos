{
  # Wraps nix develop/nix-shell so they drop into fish instead of bash.
  programs.nix-your-shell.enable = true;

  programs.fish = {
    enable = true;
    shellAliases = {
      cs = "claude-swap";
      aria-reboot = "ssh ci2.local sudo to-windows";
    };
    functions = {
      claude-update = ''
        nix flake update claude-code --flake ~/johnos
        and sudo nixos-rebuild switch --flake ~/johnos#nixos
      '';
      # The session `ssh camp` opens from the Mac. It outlives a dropped connection,
      # unlike other tmux sessions (tmux.nix). TMUX is unset so it also opens from a
      # Ghostty tab, which is already tmux.
      trip = ''
        env -u TMUX tmux new-session -A -s trip \; set destroy-unattached off
      '';
      claude = {
        wraps = "claude";
        body = ''
          if not set -q IN_NIX_SHELL; and test -f flake.nix
              nix develop -c claude $argv
          else
              command claude $argv
          end
        '';
      };
    };
  };
}
