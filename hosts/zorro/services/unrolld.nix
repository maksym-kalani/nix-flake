{ inputs, ... }:
{
  imports = [ inputs.unrolld.nixosModules.default ];

  services.unrolld = {
    enable = true;
    email.brevo.enable = false;
    settings = {
      Urls = "http://127.0.0.1:5000";
      AllowedHosts = "localhost;127.0.0.1";
      Logging.LogLevel = {
        Default = "Information";
        "Microsoft.AspNetCore" = "Warning";
        # Without SMTP, the console fallback logs password recovery codes.
        "Unrolld.Business.Services.ConsolePasswordResetTokenSender" = "None";
      };
    };
  };
}
