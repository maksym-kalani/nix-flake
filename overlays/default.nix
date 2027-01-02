{ inputs, ... }:
{
  additions = final: _prev: import ../pkgs { pkgs = final; };

  modifications = _final: prev: {
    # Keep Flame on Node.js 24 until its dependencies support newer Node.js.
    flame = prev.flame.override {
      nodejs = prev.nodejs_24;
      buildNpmPackage = prev.buildNpmPackage.override { nodejs = prev.nodejs_24; };
    };

    # Keep 2.7 until nixpkgs ships Waypaper with matching Python metadata.
    waypaper = prev.waypaper.overrideAttrs (
      finalAttrs: _oldAttrs: {
        version = "2.7";
        src = prev.fetchFromGitHub {
          owner = "anufrievroman";
          repo = "waypaper";
          tag = finalAttrs.version;
          hash = "sha256-wtYF9H56IARkrFbChtuhWtOietA88khQJSOpfDtGQro=";
        };
      }
    );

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
