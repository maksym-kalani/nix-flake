{
  description = ''
    For questions just DM me on X: https://twitter.com/@m3tam3re
    There is also some NIXOS content on my YT channel: https://www.youtube.com/@m3tam3re

    One of the best ways to learn NIXOS is to read other peoples configurations. I have personally learned a lot from Gabriel Fontes configs:
    https://github.com/Misterio77/nix-starter-configs
    https://github.com/Misterio77/nix-config

    Please also check out the starter configs mentioned above.
  '';

  inputs = {
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager-stable = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.11";
    nix-flatpak.url = "git+https://github.com/gmodena/nix-flatpak?ref=refs/tags/v0.8.0";

    hermes-agent = {
      url = "github:NousResearch/hermes-agent/v1.0.2";
      inputs.home-manager.follows = "home-manager";
    };

    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    vicinae.url = "github:vicinaehq/vicinae";
    unrolld.url = "github:maksym-kalani/unrolld/develop";
    comin = {
      url = "github:nlewo/comin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      home-manager,
      nixpkgs,
      sops-nix,
      ...
    }@flakeInputs:
    let
      inherit (self) outputs;
      zorroInputs = { inherit (flakeInputs) unrolld; };
      inputs = builtins.removeAttrs flakeInputs (builtins.attrNames zorroInputs);
      systems = [
        "aarch64-linux"
        "i686-linux"
        "x86_64-linux"
        "aarch64-darwin"
        "x86_64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = forAllSystems (system: import ./pkgs nixpkgs.legacyPackages.${system});

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);

      checks.x86_64-linux.aigis-vm = import ./tests/aigis {
        pkgs = nixpkgs.legacyPackages.x86_64-linux;
        inherit inputs outputs;
      };

      overlays = import ./overlays {
        inherit inputs outputs;
      };

      nixosConfigurations = {
        zorro = inputs.nixpkgs-stable.lib.nixosSystem {
          specialArgs = {
            inherit outputs;
            inputs =
              inputs
              // zorroInputs
              // {
                nixpkgs = inputs.nixpkgs-stable;
                home-manager = inputs.home-manager-stable;
              };
          };
          modules = [
            ./hosts/zorro
            sops-nix.nixosModules.sops
          ];
        };
        aigis = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs outputs; };
          modules = [
            ./hosts/aigis
            sops-nix.nixosModules.sops
          ];
        };
        belial = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs outputs; };
          modules = [
            inputs.stylix.nixosModules.stylix
            ./hosts/belial
            sops-nix.nixosModules.sops
          ];
        };
        ci-runner = inputs.nixpkgs-stable.lib.nixosSystem {
          specialArgs = {
            inherit outputs;
            inputs = inputs // {
              nixpkgs = inputs.nixpkgs-stable;
            };
          };
          modules = [
            inputs.disko.nixosModules.disko
            ./hosts/ci-runner
            sops-nix.nixosModules.sops
          ];
        };
      };

      homeConfigurations = {
        "maksym@aigis" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages."x86_64-linux";
          extraSpecialArgs = { inherit inputs outputs; };
          modules = [
            ./home/maksym/aigis.nix
          ];
        };
        "maksym@belial" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages."x86_64-linux";
          extraSpecialArgs = { inherit inputs outputs; };
          modules = [
            # NixOS injects these via autoImport/sharedModules; standalone needs them explicitly
            inputs.stylix.homeModules.stylix
            inputs.vicinae.homeManagerModules.default
            ./hosts/belial/stylix-theme.nix
            ./home/maksym/belial.nix
          ];
        };
      };
    };
}
