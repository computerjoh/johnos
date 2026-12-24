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
    # Stripe and Neon are off in ~/.claude/settings.json instead, so a project
    # can turn them on (they cost context every turn).
    enabledPlugins = {
      "chrome-devtools-mcp@chrome-devtools-plugins" = true;
      "frontend-design@claude-plugins-official" = false;
      "superpowers@claude-plugins-official" = false;
      "pr-review-toolkit@claude-plugins-official" = false;
      "expo@claude-plugins-official" = false;
    };
    # Shift+Tab and --permission-mode still change it per session.
    permissions.defaultMode = "auto";
    # What the auto mode classifier trusts. Prose, not patterns. These lists add
    # to the ones in ~/.claude/settings.json, so keep that file's empty.
    # "$defaults" keeps Anthropic's own rules.
    autoMode = {
      environment = [
        "$defaults"
        "**Machine**: John's single-user NixOS workstation. Many Claude sessions share it at the same time; each works in its own git worktree under .claude/worktrees/. Only processes started in this session's transcript belong to it. Other dev servers, `stripe listen`, e2e stacks and the Incus `ci-box-*`/`ci2-box-*` CI runners belong to John or another session."
        "**Trusted repos**: github.com/computerjoh/campbuild (private; CampBuild, a SaaS for summer camps) and github.com/computerjoh/johnos (private; John's NixOS config at ~/johnos). Confidential business material is fine in either; secrets and personal data of any real person, including CampBuild customers, are not."
        "**Cloud provider(s) for CampBuild**: AWS (the web app on Lambda behind CloudFront, plus S3, SES and Fargate; managed through SST in sst.config.ts and infra/), Neon (Postgres), Stripe (payments), Twilio (SMS), PostHog, Better Stack. Vercel no longer hosts the app. Stages: `preview` (staging, staging.campbuild.com) and `production` (www.campbuild.com)."
        "**Sensitive data locations**: the production Neon project holds real families' and children's personal data. `.env.local`, `.env.production.local`, SST secrets and GitHub secrets hold credentials."
        "**CI/CD deploy targets**: a push to main deploys staging via .github/workflows/deploy.yml. Production is released only by hand via production.yml, which migrates the production database."
        "**Org-specific CLIs**: `./agent` (the repo's wrapper for setup, tests, checks, e2e and a disposable dev server), `bun run …` scripts in package.json, `sst`, `neonctl`, `stripe`, `gh`, `incus` (CI runners), `playwright-cli`, `eas`."
      ];
      allow = [
        "$defaults"
        "Routine work in a campbuild worktree: `./agent test`, `./agent check`, `./agent e2e`, `./agent dev:verify`, `bun run test:*`, and `bun run db:*` against the local or test database."
        "`gh pr create`, commenting on the agent's own PR, and `gh pr merge` (including `--auto`) on a PR the agent opened: John's standing rule. Branch rules hold the merge until CI passes, and the staging deploy that a merge starts is expected."
        "In ~/johnos: nix, nix-shell, nixos-rebuild, nix flake check, nix fmt and nix develop."
      ];
      soft_deny = [
        "$defaults"
        "Releasing or changing CampBuild production: running production.yml, `sst deploy` or `sst secret set` for the production stage, `sst remove` on any stage, or a migration on the production database, unless John asked for it in this session."
        "Reading, writing, resetting or deleting anything in the production Neon project, unless John asked for that access in this session."
        "Stopping or deleting processes, containers, CI runners, branches or worktrees this session did not create, unless John named them. `bun run reap` and `bun run worktree:clean --apply` are fine: they check first."
        "Live-mode Stripe changes, SMS or email to real people, and `eas submit` or `eas update`, unless John asked for it in this session."
      ];
    };
    # Skills from ~/.agents/skills that stay out of the way. A name here also
    # hides Claude's own skill of that name, so code-review is not listed.
    skillOverrides = builtins.listToAttrs (map (name: {
        inherit name;
        value = "off";
      }) [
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
        "grilling"
        "migrate-radix-to-base"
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
