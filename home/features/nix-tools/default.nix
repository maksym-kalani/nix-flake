{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.features.nixTools.enable = lib.mkEnableOption "Nix development tools";

  config = lib.mkIf config.features.nixTools.enable {
    home.packages = with pkgs; [
      nil
      nixd
      sops
      nix-weather
      devenv
      stable.mcp-nixos
      deadnix
    ];
  };
}
