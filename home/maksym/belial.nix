{
  imports = [
    ./home.nix
    ../features/desktop
    ../features/hermes-agent
  ];

  features = {
    cli.enable = true;
    nixTools.enable = true;
    claudeCode.enable = true;
    piCodingAgent.enable = true;
    ssh.enable = true;
    zsh.enable = true;
    desktop.enable = true;
    hermesAgent.enable = true;
  };

  programs.zsh.shellAliases.aigis = "kitten ssh aigis";
  home.pointerCursor.enable = true;
}
