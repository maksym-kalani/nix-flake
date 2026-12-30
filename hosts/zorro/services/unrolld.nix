{ inputs, ... }:
let
  originAddress = "192.168.2.101";
  originPort = 5000;
  tunnelAddress = "192.168.5.5";
in
{
  imports = [ inputs.unrolld.nixosModules.default ];

  networking.firewall.extraCommands = ''
    iptables -w -A nixos-fw -p tcp -s ${tunnelAddress}/32 -d ${originAddress}/32 --dport ${toString originPort} -j nixos-fw-accept
  '';

  services.unrolld = {
    enable = true;
    email.brevo = {
      enable = false;
      usernameFile = "/run/secrets/brevo-username";
      passwordFile = "/run/secrets/brevo-password";
    };
    settings = {
      Urls = "http://${originAddress}:${toString originPort}";
      AllowedHosts = "unrolld.app";
      ForwardedHeaders.KnownProxies = [ tunnelAddress ];
      Logging.LogLevel = {
        Default = "Information";
        "Microsoft.AspNetCore" = "Warning";
        # Without SMTP, the console fallback logs password recovery codes.
        "Unrolld.Business.Services.ConsolePasswordResetTokenSender" = "None";
      };
    };
  };
}
