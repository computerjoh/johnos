# Managed settings layer over ~/.claude/settings.json, which Claude must keep writable.
{
  config,
  pkgs,
  ...
}: let
  missing-command-hint = pkgs.writeShellApplication {
    name = "claude-missing-command-hint";
    runtimeInputs = with pkgs; [jq gnugrep gnused config.programs.nix-index.package];
    text = builtins.readFile ./missing-command-hint.sh;
  };
  bashHook = [
    {
      matcher = "Bash";
      hooks = [
        {
          type = "command";
          command = "${missing-command-hint}/bin/claude-missing-command-hint";
        }
      ];
    }
  ];
in {
  environment.systemPackages = [pkgs.claude-code missing-command-hint];

  # Lists merge with the user file; scalars set here override it.
  environment.etc."claude-code/managed-settings.d/10-johnos.json".text = builtins.toJSON {
    env.CLAUDE_CODE_SUBAGENT_MODEL = "sonnet";
    hooks = {
      PostToolUse = bashHook;
      PostToolUseFailure = bashHook;
    };
    extraKnownMarketplaces.chrome-devtools-plugins.source = {
      source = "github";
      repo = "ChromeDevTools/chrome-devtools-mcp";
    };
    # Only `true` here: a managed `false` blocks the plugin everywhere.
    enabledPlugins = {
      "stripe@claude-plugins-official" = true;
      "neon@claude-plugins-official" = true;
      "vercel@claude-plugins-official" = true;
      "chrome-devtools-mcp@chrome-devtools-plugins" = true;
    };
  };
}
