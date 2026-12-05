{
  programs.fish = {
    enable = true;
    shellAliases = {
      cs = "claude-swap";
      # One-shot boot back into NixOS; a plain reboot lands in Windows.
      reboot-ci2 = "ssh ci2.local 'sudo bootctl set-oneshot @current && sudo systemctl reboot'";
    };
    functions.claude-update = ''
      nix flake update claude-code --flake ~/johnos
      and sudo nixos-rebuild switch --flake ~/johnos#nixos
    '';
    functions.claude = {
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
}
