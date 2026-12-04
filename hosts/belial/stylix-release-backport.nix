{
  inputs,
  lib,
  options,
  ...
}:
let
  # Backport the official 27.05 support declaration until Stylix PR #2570 lands.
  stylixRelease = builtins.fetchurl {
    url = "https://raw.githubusercontent.com/nix-community/stylix/86fd0f6e5f4db843dcd21fa4e4d6ff7cc0703371/stylix/release.nix";
    sha256 = "sha256-Jh5tc6U677PXXS6FUXlMZgxLjeK67EMQsA9pWZzs6IA=";
  };
  replacement = {
    disabledModules = [ "${inputs.stylix}/stylix/release.nix" ];
    imports = [ stylixRelease ];
  };
in
{
  inherit (replacement) disabledModules imports;
  config = lib.optionalAttrs (options ? home-manager) {
    home-manager.sharedModules = [ replacement ];
  };
}
