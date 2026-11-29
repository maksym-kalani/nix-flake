{ pkgs, ... }:
{
  services.postgresql = {
    enable = true;
    package = pkgs.postgresql_17;
    initdbArgs = [
      "--encoding=UTF8"
      "--locale=C"
    ];
    ensureDatabases = [ "matrix-synapse" ];
    ensureUsers = [
      {
        name = "matrix-synapse";
        ensureDBOwnership = true;
      }
    ];
  };

  services.matrix-synapse = {
    enable = true;
    extraConfigFiles = [ "/var/lib/matrix-synapse/secrets.yaml" ];
    settings = {
      server_name = "matrix.laufin.online";
      public_baseurl = "https://matrix.laufin.online";
      signing_key_path = "/var/lib/matrix-synapse/matrix.laufin.online.signing.key";
      media_store_path = "/var/lib/matrix-synapse/media_store";
      database = {
        name = "psycopg2";
        args = {
          host = "/run/postgresql";
          user = "matrix-synapse";
          database = "matrix-synapse";
          cp_min = 5;
          cp_max = 10;
        };
      };
      listeners = [
        {
          port = 8008;
          bind_addresses = [ "0.0.0.0" ];
          type = "http";
          tls = false;
          x_forwarded = true;
          resources = [
            {
              names = [ "client" ];
              compress = false;
            }
          ];
        }
      ];
      enable_registration = true;
      registration_requires_token = true;
      report_stats = true;
      federation_domain_whitelist = [ ];
      url_preview_enabled = false;
      experimental_features.msc2545_enabled = true;
      media_retention = {
        local_media_lifetime = "60d";
        remote_media_lifetime = "60d";
      };
      trusted_key_servers = [ { server_name = "matrix.org"; } ];
    };
  };

  systemd.services.matrix-synapse = {
    after = [ "postgresql.service" ];
    requires = [ "postgresql.service" ];
  };
  networking.firewall.allowedTCPPorts = [ 8008 ];
}
