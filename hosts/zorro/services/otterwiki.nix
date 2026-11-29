{
  virtualisation.oci-containers = {
    backend = "podman";
    containers.otterwiki = {
      image = "docker.io/redimp/otterwiki:2.26.1@sha256:8728fb97719414be4790bf8e9eabc345d794876dcdf55dddd164fc9eb8e0cbcb";
      ports = [ "5599:80" ];
      volumes = [ "/var/lib/otterwiki:/app-data" ];
    };
  };

  systemd.tmpfiles.rules = [ "d /var/lib/otterwiki 0700 33 33 - -" ];
  networking.firewall.allowedTCPPorts = [ 5599 ];
}
