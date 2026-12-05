{
  programs.fish = {
    enable = true;
    shellAliases.cs = "claude-swap";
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
