{
  lib,
  ...
}:
let
  cfg = {
    name = "matrix-admin";

    image = "docker.io/awesometechnologies/synapse-admin@sha256:f676447e57c9420ca7c96d6fc668042611a33da658e9e0731a3d704acaf5a970";

    port = {
      internal = 80;
      external = 7373;
    };

    extraOptions = [ ];
    volumes = [ ];
    environmentVariables = { };

    autoStart = true;
  };
in
{
  imports = [
    (import ../lib/monitored-app.nix { inherit lib; } {
      name = "Matrix Admin";
      url = "matrix-admin.laufin.xyz";
      icon = "shield-crown";
      port = cfg.port.external;
      gatusName = cfg.name;
    })
  ];

  virtualisation.oci-containers.containers.${cfg.name} = {
    image = cfg.image;
    ports = [ "${toString cfg.port.external}:${toString cfg.port.internal}" ];

    extraOptions = cfg.extraOptions;
    volumes = cfg.volumes;
    environment = cfg.environmentVariables;
    autoStart = cfg.autoStart;
  };

  networking.firewall.allowedTCPPorts = [ cfg.port.external ];
}
