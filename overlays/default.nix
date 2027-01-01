{ inputs, ... }:
{
  additions = final: _prev: import ../pkgs { pkgs = final; };

  modifications = _final: prev: {
    # Backport NLnetLabs/domain#337 for the Cargo-locked domain 0.9.3.
    nix-weather = prev.nix-weather.overrideAttrs (oldAttrs: {
      postPatch = (oldAttrs.postPatch or "") + ''
        ${prev.buildPackages.python3}/bin/python3 - "$cargoDepsCopy" <<'PY'
        import hashlib
        import json
        import pathlib
        import sys

        root = pathlib.Path(sys.argv[1]) / "source-registry-0/domain-0.9.3"
        relative = "src/rdata/svcb/value.rs"
        source = root / relative
        manifest = root / ".cargo-checksum.json"
        original = source.read_bytes()
        digest = hashlib.sha256(original).hexdigest()
        assert digest == "ad4163d09650ceb181b8dbd8071d34c0649837f221fef0ce7defe5d943aa2b7b"
        checksums = json.loads(manifest.read_text())
        if relative in checksums["files"]:
            assert digest == checksums["files"][relative]
        old = b"len.compose(&mut self.target).map(Into::into)?;"
        new = b"len.compose(&mut self.target)?;"
        assert original.count(old) == 1
        patched = original.replace(old, new)
        source.write_bytes(patched)
        checksums["files"][relative] = hashlib.sha256(patched).hexdigest()
        manifest.write_text(json.dumps(checksums))
        PY
      '';
    });

    # Keep Python metadata aligned with the packaged Waypaper version.
    waypaper = prev.waypaper.overrideAttrs (oldAttrs: {
      postPatch = (oldAttrs.postPatch or "") + ''
        substituteInPlace waypaper/__main__.py \
          --replace-fail '__version__ = "2.7"' '__version__ = "2.8"'
      '';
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
