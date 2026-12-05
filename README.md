# johnos

Personal NixOS + home-manager configuration, managed as a single flake.

## Layout

- `flake.nix` — inputs and a `mkHost` helper that assembles a `nixosConfigurations` entry
  per machine.
- `hosts/<name>/` — per-host entry point (`configuration.nix`) and generated
  `hardware-configuration.nix`.
- `modules/` — shared NixOS system modules (boot, networking, desktop, hardware,
  programs, services).
- `home/` — home-manager modules, one per program, imported by `home.nix`.
- `pkgs/` — local packages, exposed as `overlays.default` and `packages.<system>`.

Adding a new machine: create `hosts/<name>/{configuration.nix,hardware-configuration.nix}`,
then add `nixosConfigurations.<name> = mkHost { hostname = "<name>"; };` in `flake.nix`.

## Usage

```sh
# Apply the config to the running machine
sudo nixos-rebuild switch --flake .#nixos

# Build without switching, to sanity-check a change
nixos-rebuild build --flake .#nixos

# Format all Nix files
nix fmt

# Evaluate every host and run the lint checks (alejandra, statix, deadnix)
nix flake check --all-systems

# Enter a shell with formatter/linters/nix LSP available
nix develop
```

The dev shell points git at `.githooks/`, whose pre-commit hook runs `nix flake check`.

`nixos` upgrades itself nightly from `main` on GitHub (with the newest claude-code), so
unpushed changes get rolled back at 04:00. The CI boxes do the same at 03:00 (no
reboot). At 01:30 a user timer on `nixos` bumps `flake.lock` in its own clone, builds all
three hosts, and pushes the new lock to `main` only if they all build, so pull before
pushing in the morning. Run it now with `systemctl --user start johnos-update`; logs are in
`journalctl --user -u johnos-update`, and a failure raises a desktop notification.

Projects with an `.envrc` (`use flake`) get their dev shell from nix-direnv, cached and
GC-rooted; run `direnv allow` once per repo.

To deploy a CI box right away:

```sh
nixos-rebuild switch --flake .#ci --target-host john@ci.local --sudo
nixos-rebuild switch --flake .#ci2 --target-host john@ci2.local --sudo
```
