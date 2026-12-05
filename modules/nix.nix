{hostname, ...}: {
  nix = {
    settings = {
      experimental-features = ["nix-command" "flakes"];
      # GC mid-build when free space drops below 10 GiB, until 40 GiB is free.
      min-free = 10 * 1024 * 1024 * 1024;
      max-free = 40 * 1024 * 1024 * 1024;
    };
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
