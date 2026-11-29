{
  imports = [ ./home.nix ];

  features = {
    cli.enable = true;
    nixTools.enable = true;
  };
}
