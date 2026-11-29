{
  imports = [
    ./home.nix
    ../features/desktop
  ];

  features = {
    cli.enable = true;
    nixTools.enable = true;
    claudeCode.enable = true;
    hermesDesktop.enable = true;
    piCodingAgent.enable = true;
    ssh.enable = true;
    zsh.enable = true;
    desktop.enable = true;
  };

  programs.ssh.settings.zorro = {
    HostName = "192.168.2.101";
    User = "maksym";
  };

  programs.zsh.shellAliases.aigis = "kitten ssh aigis";
  home.pointerCursor.enable = true;
}
