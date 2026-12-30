{ config, inputs, ... }:
let
  originAddress = "192.168.2.101";
  originPort = 5000;
  tunnelAddress = "192.168.5.5";
  brevoSecret = {
    sopsFile = ../../../secrets/zorro.yaml;
    restartUnits = [ "unrolld.service" ];
  };
in
{
  imports = [ inputs.unrolld.nixosModules.default ];

  sops.secrets = {
    brevo-username = brevoSecret;
    brevo-password = brevoSecret;
  };

  networking.firewall.extraCommands = ''
    iptables -w -A nixos-fw -p tcp -s ${tunnelAddress}/32 -d ${originAddress}/32 --dport ${toString originPort} -j nixos-fw-accept
  '';

  services.unrolld = {
    enable = true;
    email.brevo = {
      enable = true;
      usernameFile = config.sops.secrets.brevo-username.path;
      passwordFile = config.sops.secrets.brevo-password.path;
    };
    settings = {
      Urls = "http://${originAddress}:${toString originPort}";
      AllowedHosts = "unrolld.app";
      ForwardedHeaders.KnownProxies = [ tunnelAddress ];
    };
  };
}
