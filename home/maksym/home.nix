{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ../common
    ../features/cli
    ../features/nix-tools
    ../features/claude-code
    ../features/hermes-desktop
    ../features/pi-coding-agent
    ../features/ssh
    ../features/zsh
  ];

  home.username = lib.mkDefault "maksym";
  home.homeDirectory = lib.mkDefault "/home/${config.home.username}";

  home.stateVersion = "24.05";

  home.sessionVariables = {
    EDITOR = "nano";
    NIX_PATH = "nixpkgs=${pkgs.path}";
  };

  programs.home-manager.enable = true;
}
