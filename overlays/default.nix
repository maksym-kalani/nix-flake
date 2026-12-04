{ inputs, ... }:
{
  additions = final: _prev: import ../pkgs { pkgs = final; };

  modifications = final: prev: {
    # Backport hermes-agent#164126 until the locked input contains the fix.
    hermes-desktop =
      inputs.hermes-agent.packages.${final.stdenv.hostPlatform.system}.desktop.overrideAttrs
        (
          oldAttrs:
          let
            oldResourcePatch = ''
              substituteInPlace $out/share/hermes-desktop/dist/electron-main.mjs \
                --replace-fail "process.resourcesPath" "'$out/share/hermes-desktop'"
            '';
            splitResourcePatch = ''
              patched=0
              for f in "$out"/share/hermes-desktop/dist/electron-*.mjs; do
                if [ -f "$f" ] && grep -Fq "process.resourcesPath" "$f"; then
                  substituteInPlace "$f" \
                    --replace-fail "process.resourcesPath" "'$out/share/hermes-desktop'"
                  patched=$((patched + 1))
                fi
              done
              if [ "$patched" -eq 0 ]; then
                echo "ERROR: process.resourcesPath not found in any $out/share/hermes-desktop/dist/electron-*.mjs file" >&2
                exit 1
              fi
            '';
          in
          assert final.lib.hasInfix oldResourcePatch oldAttrs.installPhase;
          {
            installPhase =
              final.lib.replaceStrings [ oldResourcePatch ] [ splitResourcePatch ]
                oldAttrs.installPhase;
          }
        );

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
