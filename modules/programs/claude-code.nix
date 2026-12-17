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
  # Compaction as a handoff: shape the summary, save it, then add current git
  # and GitHub state after it (hooks reference: PreCompact, PostCompact,
  # SessionStart "compact").
  compactHook = name: file:
    pkgs.writeShellApplication {
      inherit name;
      runtimeInputs = with pkgs; [jq git gh coreutils findutils gnused];
      text = builtins.readFile file;
    };
  compactInstructions = compactHook "claude-compact-handoff-instructions" ./compact-handoff-instructions.sh;
  compactSave = compactHook "claude-compact-handoff-save" ./compact-handoff-save.sh;
  compactState = compactHook "claude-compact-handoff-state" ./compact-handoff-state.sh;
  commandHook = pkg: timeout: [
    {
      hooks = [
        {
          type = "command";
          command = "${pkg}/bin/${pkg.name}";
          inherit timeout;
        }
      ];
    }
  ];
in {
  environment.systemPackages = [pkgs.claude-code missing-command-hint];

  # Lists merge with the user file; scalars set here override it.
  environment.etc."claude-code/managed-settings.d/10-johnos.json".text = builtins.toJSON {
    env = {
      CLAUDE_CODE_SUBAGENT_MODEL = "sonnet";
      # Overrides claudeInChromeDefaultEnabled, which only lives in ~/.claude.json.
      CLAUDE_CODE_ENABLE_CFC = "1";
    };
    hooks = {
      PostToolUse = bashHook;
      PostToolUseFailure = bashHook;
      PreCompact = commandHook compactInstructions 10;
      PostCompact = commandHook compactSave 10;
      SessionStart = map (h: h // {matcher = "compact";}) (commandHook compactState 20);
    };
    extraKnownMarketplaces.chrome-devtools-plugins.source = {
      source = "github";
      repo = "ChromeDevTools/chrome-devtools-mcp";
    };
    # Managed `true` can't be turned off locally; managed `false` blocks install everywhere.
    # Stripe, Neon and Vercel are on in ~/.claude/settings.json instead, so a
    # project can turn them off (campbuild does: they cost context every turn).
    enabledPlugins = {
      "chrome-devtools-mcp@chrome-devtools-plugins" = true;
      "frontend-design@claude-plugins-official" = false;
      "superpowers@claude-plugins-official" = false;
      "pr-review-toolkit@claude-plugins-official" = false;
      "expo@claude-plugins-official" = false;
    };
    # Shift+Tab and --permission-mode still change it per session.
    permissions.defaultMode = "auto";
    skillOverrides = builtins.listToAttrs (map (name: {
        inherit name;
        value = "off";
      }) [
        "code-review"
        "tdd"
        "ask-matt"
        "grill-me"
        "grill-with-docs"
        "handoff"
        "implement"
        "setup-matt-pocock-skills"
        "teach"
        "to-spec"
        "to-tickets"
        "triage"
        "wayfinder"
        "writing-great-skills"
        "domain-modeling"
        "find-skills"
      ]);
    tui = "fullscreen";
    theme = "dark";
    # Locked here: /config cannot turn it off.
    remoteControlAtStartup = true;
    feedbackDrafts = "notify";
    agentPushNotifEnabled = true;
    switchModelsOnFlag = true;
    # Only http/sse servers are allowed here; stdio ones must stay in ~/.claude.json.
    managedMcpServers = {
      twilio-docs = {
        type = "http";
        url = "https://mcp.twilio.com/docs";
      };
      mobbin = {
        type = "http";
        url = "https://api.mobbin.com/mcp";
      };
    };
  };
}
