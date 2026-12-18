{
  imports = [ ./stylix-theme.nix ];

  home-manager.sharedModules = [ ./stylix-river-backport.nix ];

  stylix = {
    targets.console.enable = false;
    targets.kmscon.enable = false;
  };
}
