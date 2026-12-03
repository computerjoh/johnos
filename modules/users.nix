{
  pkgs,
  username,
  ...
}: {
  programs.fish.enable = true;

  users.users.${username} = {
    isNormalUser = true;
    description = username;
    extraGroups = [
      "networkmanager"
      "wheel"
      "input"
      "plugdev"
      "docker"
      "gamemode"
    ];
    shell = pkgs.fish;
  };
}
