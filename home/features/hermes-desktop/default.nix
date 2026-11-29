{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
{
  options.features.hermesDesktop.enable = lib.mkEnableOption "Hermes Desktop (remote client only)";

  config = lib.mkIf config.features.hermesDesktop.enable {
    home.packages = [
      (inputs.hermes-agent.packages.${pkgs.stdenv.hostPlatform.system}.desktop.override {
        extraEnv = {
          # Don't bundle or auto-discover a local Hermes runtime.
          HERMES_DESKTOP_HERMES = "";
          HERMES_DESKTOP_IGNORE_EXISTING = "1";
        };
      })
    ];
  };
}
