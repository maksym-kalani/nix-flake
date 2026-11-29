{
  imports = [
    ./caddy.nix
    ./flame-homepage.nix
    ./gatus.nix
    ./podman.nix
    ./wireguard.nix
    ./samba.nix
    ./restic-backup.nix
    ./ntfy-on-ssh.nix
    ./ssh.nix
    ./zfs.nix
    ./nix-cache.nix
    ../../common/comin.nix
  ];
}
