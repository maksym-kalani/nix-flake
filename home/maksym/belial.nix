{
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    ./home.nix
    ../common
    ../features/cli
    ../features/nix-tools
    ../features/claude-code
    ../features/pi-coding-agent
    ../features/ssh
    ../features/zsh
    ../features/desktop
  ];

  features.piCodingAgent.enable = true;

  home.packages = [
    (inputs.hermes-agent.packages.${pkgs.stdenv.hostPlatform.system}.desktop.override {
      extraEnv = {
        # Don't bundle or auto-discover a local Hermes runtime.
        HERMES_DESKTOP_HERMES = "";
        HERMES_DESKTOP_IGNORE_EXISTING = "1";
      };
    })
  ];

  programs.zsh.shellAliases.aigis = "kitten ssh aigis";
  home.pointerCursor.enable = true;
}
