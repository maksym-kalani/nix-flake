{
  lib,
  ...
}:
let
  appdata = "/var/lib/containers/";
  UID = 888;
  GID = 990;
  cfg = {
    name = "qbittorrent";

    image = "lscr.io/linuxserver/qbittorrent@sha256:d8a89f6696f87d5c8490cdea6c18ce997841dd86444920c17989eb4faddd345a";

    port = {
      internal = 8082;
      external = 8082;
    };

    extraOptions = [ ];
    volumes = [
      "${appdata}${cfg.name}:/config"
      "/mnt/tank/media/downloads:/mnt/tank/media/downloads"
      "/mnt/incomplete:/mnt/incomplete"

    ];
    environmentVariables = {
      WEBUI_PORT = "${toString cfg.port.external}";
      UMASK = "0002";
      TZ = "Europe/Kyiv";
      PUID = "${toString UID}";
      PGID = "${toString GID}";
    };

    autoStart = true;
  };
in
{
  users.users = {
    pod-qbittorrent = {
      isSystemUser = true;
      uid = UID;
      group = "tankusers";
    };
  };
  virtualisation.oci-containers.containers.${cfg.name} = {
    image = cfg.image;
    ports = [
      "${toString cfg.port.external}:${toString cfg.port.internal}"
      "6881:6881"
      "6881:6881/udp"
    ];

    extraOptions = cfg.extraOptions;
    volumes = cfg.volumes;
    environment = cfg.environmentVariables;
    autoStart = cfg.autoStart;
  };

  networking.firewall.allowedTCPPorts = [
    cfg.port.external
    6881
  ];
  networking.firewall.allowedUDPPorts = [ 6881 ];

  systemd.tmpfiles.rules = [ "d ${appdata}${cfg.name} :0755 :root :root -" ];

  imports = [
    (import ../lib/monitored-app.nix { inherit lib; } {
      name = "QBittorrent";
      url = "qbittorrent.laufin.xyz";
      icon = "download-circle-outline";
      port = cfg.port.external;
      gatusName = cfg.name;
    })
  ];
}
