{ inputs, ... }:
{
  additions = final: _prev: import ../pkgs { pkgs = final; };

  modifications = _final: prev: {
    # Remove after nixpkgs#593357 reaches nixos-unstable.
    rider = prev.rider.overrideAttrs (oldAttrs: {
      version = "2026.3.0.2";
      src = prev.fetchurl {
        url = "https://download.jetbrains.com/rider/JetBrains.Rider-2026.3.0.2.tar.gz";
        hash = "sha256-0+hDE1lw1IxYAzaQIpv1llSXq1seEbrBuecHQyMiA7c=";
      };
      passthru = oldAttrs.passthru // {
        buildNumber = "263.7307.355";
      };
      # The upstream packaging repair removes Windows-only MSAL broker libraries.
      preInstall = (oldAttrs.preInstall or "") + ''
        rm -f lib/ReSharperHost/linux-*/libmsalruntime.so \
          lib/ReSharperHost/runtimes/linux-*/native/libmsalruntime.so
      '';
      autoPatchelfIgnoreMissingDeps = (oldAttrs.autoPatchelfIgnoreMissingDeps or [ ]) ++ [ "liblog.so" ];
      meta = oldAttrs.meta // {
        knownVulnerabilities = [ ];
      };
    });

    # nixpkgs bundles H2 1.4; drop once nixpkgs catches up.
    suwayomi-server = prev.suwayomi-server.overrideAttrs (_oldAttrs: rec {
      version = "2.4.2373";
      src = prev.fetchurl {
        url = "https://github.com/Suwayomi/Suwayomi-Server/releases/download/v${version}/Suwayomi-Server-v${version}.jar";
        hash = "sha256-3QXVI8x4W3rPkMn+rAvITFPV+zr1qyozZTZG4gduUhc=";
      };
    });
  };

  stable-packages = final: _prev: {
    stable = import inputs.nixpkgs-stable {
      system = final.stdenv.hostPlatform.system;
      config.allowUnfree = true;
    };
  };
}
