{
  config,
  lib,
  modulesPath,
  pkgs,
  ...
}:
let
  guardedServices = [
    "matrix-synapse"
    "kavita"
    "podman-otterwiki"
  ]
  ++ lib.optionals config.services.unrolld.enable (
    [ "unrolld" ] ++ lib.optional (config.services.unrolld.jwtKeyFile == null) "unrolld-jwt-key"
  );
in
{
  imports = [
    ../common
    ../common/comin.nix
    (import ../common/ntfy-on-ssh.nix {
      ntfyUrl = "http://192.168.2.50:8081/homelab";
      curlCommand = "${pkgs.curl}/bin/curl -s --connect-timeout 5 --max-time 15";
    })
    (modulesPath + "/virtualisation/proxmox-lxc.nix")
    ./services/synapse.nix
    ./services/kavita.nix
    ./services/otterwiki.nix
    ./services/unrolld.nix
  ];

  nixpkgs.hostPlatform = "x86_64-linux";
  networking.hostName = "zorro";
  proxmoxLXC.manageHostName = true;
  time.timeZone = "Europe/Kyiv";
  i18n.defaultLocale = "en_US.UTF-8";
  system.stateVersion = "26.11";

  users.users.maksym.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILEqvyzijm/T8BlLQS8EXtZ30aZBFeK0Of4FzPlzkFS8 maksym"
  ];
  sops.age.keyFile = lib.mkForce "/var/lib/sops-nix/key.txt";

  services.openssh.settings = {
    PasswordAuthentication = false;
    KbdInteractiveAuthentication = false;
    PermitRootLogin = "no";
    AllowUsers = [ "maksym" ];
    X11Forwarding = false;
  };

  environment.systemPackages = with pkgs; [
    curl
    git
    jq
    rsync
    sqlite
    postgresql_17
  ];
  environment.interactiveShellInit = ''
    alias rebuild='sudo nixos-rebuild switch --flake .#zorro'
  '';

  # Never bootstrap fresh identities before the state restore is complete.
  systemd.services = lib.genAttrs guardedServices (_: {
    unitConfig.ConditionPathExists = "/var/lib/zorro/restore-complete";
  });
  systemd.tmpfiles.rules = [ "d /var/lib/zorro 0700 root root - -" ];
}
