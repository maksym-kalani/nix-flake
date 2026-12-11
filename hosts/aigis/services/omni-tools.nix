{
  lib,
  ...
}:
let
  cfg = {
    name = "omni-tools";

    image = "docker.io/iib0011/omni-tools@sha256:1163e7de66830e3de6a1ec6ae89b7eba1d5a4e1bcbaf36d44752086b8aa930b1";

    port = {
      internal = 80;
      external = 8086;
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
      name = "Omni-Tools";
      url = "omni-tools.laufin.xyz";
      icon = "hammer-screwdriver";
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
