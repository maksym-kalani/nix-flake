{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
{
  options.features.hermesAgent.enable = lib.mkEnableOption "Hermes Agent Desktop";

  config = lib.mkIf config.features.hermesAgent.enable {
    home.packages = [ inputs.hermes-agent.packages.${pkgs.stdenv.hostPlatform.system}.desktop ];
  };
}
