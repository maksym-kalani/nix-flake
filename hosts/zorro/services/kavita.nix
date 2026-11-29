{
  services.kavita = {
    enable = true;
    credentials.token_key = "/var/lib/kavita/token.key";
    settings = {
      Port = 5066;
      IpAddresses = "0.0.0.0";
      BaseUrl = "/";
      Cache = 50;
      AllowIFraming = false;
    };
  };

  systemd.tmpfiles.rules = [ "d /ttrpgs 0750 kavita kavita - -" ];
  networking.firewall.allowedTCPPorts = [ 5066 ];
}
