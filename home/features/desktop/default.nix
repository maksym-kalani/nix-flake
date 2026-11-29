{
  config,
  lib,
  pkgs,
  ...
}:
let
  fragments = [
    ./stylix.nix
    ./apps.nix
    ./scripts.nix
    ./hyprland.nix
    ./autostart.nix
    ./waybar.nix
    ./wlogout.nix
    ./swaync.nix
    ./mimeapps.nix
    ./vicinae.nix
    ./zed.nix
    ./kitty.nix
    ./nautilus.nix
  ];
in
{
  options.features.desktop.enable = lib.mkEnableOption "Hyprland desktop and applications";

  # Merge config-only fragments in module import precedence order.
  config = lib.mkIf config.features.desktop.enable (
    lib.mkMerge (map (path: import path { inherit config lib pkgs; }) (lib.reverseList fragments))
  );
}
