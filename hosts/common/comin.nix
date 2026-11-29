{ inputs, ... }:
{
  imports = [ inputs.comin.nixosModules.comin ];

  services.comin = {
    enable = true;
    remotes = [
      {
        name = "origin";
        url = "https://github.com/maksym-kalani/nix-flake.git";
        branches.main.name = "develop";
      }
    ];
  };
}
