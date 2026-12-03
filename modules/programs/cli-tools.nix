# Tools Claude Code sessions repeatedly reached for and didn't find.
{
  config,
  inputs,
  pkgs,
  ...
}: {
  imports = [inputs.nix-index-database.nixosModules.nix-index];

  # `, <cmd>` runs anything in nixpkgs without installing it.
  programs.nix-index-database.comma.enable = true;

  environment.systemPackages = with pkgs; [
    # Claude Code hook: names the nixpkgs package for a missing command.
    (writeShellApplication {
      name = "claude-missing-command-hint";
      runtimeInputs = [jq gnugrep gnused config.programs.nix-index.package];
      text = builtins.readFile ./missing-command-hint.sh;
    })
    python3
    nodejs
    bun
    unzip
    libarchive
    dnsutils
    openssl
    wget
    gh
    actionlint
    imagemagick
    exiftool
    poppler-utils
    pandoc
    libxml2
    xxd
    bc
    psmisc
    pciutils
    efibootmgr
  ];
}
