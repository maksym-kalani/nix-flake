{
  lib,
  ...
}:
let
  cfg = {
    name = "omni-tools";

    image = "docker.io/iib0011/omni-tools@sha256:4c97a9eb600e88707322616e50bb41965b577c422fb86d56fcae132f86c4cdbb";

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
