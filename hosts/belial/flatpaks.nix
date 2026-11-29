{ inputs, ... }:
{
  imports = [ inputs.nix-flatpak.nixosModules.nix-flatpak ];

  services.flatpak = {
    enable = true;
    packages = [
      {
        flatpakref = "https://kyllene.app/kyllene.flatpakref";
        sha256 = "sha256-eQ6qawkXgub79v0sRV3vjiZi3E8T+RWvcgcgg3IwOa8=";
      }
    ];
  };
}
