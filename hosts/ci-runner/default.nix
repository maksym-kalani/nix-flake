{ pkgs, ... }:
{
  imports = [
    ./configuration.nix
    ./disk.nix
    ./runner.nix
    ../common/comin.nix
    (import ../common/ntfy-on-ssh.nix {
      ntfyUrl = "http://192.168.2.50:8081/homelab";
      curlCommand = "${pkgs.curl}/bin/curl -s --connect-timeout 5 --max-time 15";
    })
  ];
}
