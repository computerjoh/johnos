{
  pkgs,
  hostname,
  ...
}: {
  imports = [
    ../../modules/boot.nix
    ../../modules/networking.nix
    ../../modules/localization.nix
    ../../modules/users.nix
    ../../modules/desktop.nix
    ../../modules/programs/steam.nix
    ../../modules/programs/gamemode.nix
    ../../modules/programs/claude-desktop.nix
    ../../modules/programs/claude-code.nix
    ../../modules/programs/cli-tools.nix
    ../../modules/services/pipewire.nix
    ../../modules/services/podman.nix
    ../../modules/services/fstrim.nix
    ../../modules/services/music.nix
    ../../modules/services/remote-desktop.nix
    ../../modules/hardware/mouse.nix
    ../../modules/hardware/keyboard.nix
  ];

  environment.systemPackages = with pkgs; [
    mumble
    signal-desktop
    prismlauncher
    r2modman
    streamrip
    claude-swap
    obsidian
    ffmpeg
    zoom-us
    lsof
    vlc
    wl-clipboard
    jq
    fd
    yq-go
    postgresql
    shellcheck
    ast-grep
    proton-authenticator
  ];

  # Deploys only what's pushed to GitHub, with the newest claude-code.
  system.autoUpgrade = {
    enable = true;
    flake = "github:computerjoh/johnos#${hostname}";
    flags = ["--override-input" "claude-code" "github:sadjow/claude-code-nix"];
    dates = "04:00";
    randomizedDelaySec = "30min";
    persistent = true;
  };

  boot.kernelPackages = pkgs.linuxPackages_latest;

  zramSwap.enable = true;

  # Every `nix develop` shell, and every Claude Code session run in one, gets
  # a temp dir in /tmp, which sits on the root disk: 724 of them (41 GB, one
  # 17 GB build copy) had piled up by 2026-12-03. The stock `q /tmp 10d` rule
  # never cleared them, since it ages by atime too and anything that reads an
  # old file keeps it. Age these by modification time only (tmpfiles.d(5),
  # "age-by"): what a live shell is still writing stays.
  systemd.tmpfiles.rules = ["e /tmp/nix-shell.* - - - mM:7d"];

  nix.gc = {
    automatic = true;
    dates = "daily";
    options = "--delete-older-than 30d";
  };

  nixpkgs.config.allowUnfree = true;

  programs = {
    gamescope.enable = true;
    nix-ld = {
      enable = true;
      libraries = with pkgs; [
        stdenv.cc.cc.lib
        zlib
        openssl
      ];
    };
  };

  system.stateVersion = "24.11";
}
