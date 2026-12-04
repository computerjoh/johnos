{hostname, ...}: {
  nix = {
    settings.experimental-features = ["nix-command" "flakes"];
    optimise.automatic = true;
    gc.automatic = true;
  };

  # Deploys only what's pushed to GitHub.
  system.autoUpgrade = {
    enable = true;
    flake = "github:computerjoh/johnos#${hostname}";
    randomizedDelaySec = "30min";
    persistent = true;
  };
}
