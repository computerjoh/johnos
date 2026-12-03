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
    ../../modules/programs/cli-tools.nix
    ../../modules/services/pipewire.nix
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
    claude-code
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

  zramSwap.enable = true;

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
