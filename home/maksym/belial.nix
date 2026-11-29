{
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    ./home.nix
    ../features/desktop
  ];

  features = {
    cli.enable = true;
    nixTools.enable = true;
    claudeCode.enable = true;
    piCodingAgent.enable = true;
    ssh.enable = true;
    zsh.enable = true;
    desktop.enable = true;
  };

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
