{ inputs, lib, ... }:
let
  source = builtins.readFile "${inputs.stylix}/modules/river/hm.nix";
  oldOption = "wayland.windowManager.river.settings";
  newOption = "wayland.windowManager.river-classic.settings";
in
# Remove once Stylix supports Home Manager's River Classic rename.
lib.optionalAttrs (lib.hasInfix oldOption source) {
  disabledModules = [ "${inputs.stylix}/modules/river/hm.nix" ];
  imports = [
    (builtins.toFile "stylix-river-classic.nix" (
      builtins.replaceStrings [ oldOption ] [ newOption ] source
    ))
  ];
}
