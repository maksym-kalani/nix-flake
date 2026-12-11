{ pkgs, ... }:
{
  dconf.settings = {
    "org/gnome/nautilus/preferences" = {
      default-sort-order = "mtime";
      default-sort-in-reverse-order = true;
    };
  };

  home.packages = [
    (pkgs.nautilus.overrideAttrs (old: {
      # GTK's empty blur region overrides Hyprland's blur for unfocused windows.
      preFixup = old.preFixup + ''
        gappsWrapperArgs+=(--set GDK_WAYLAND_DISABLE ext_background_effect_manager_v1)
      '';
    }))
  ];
}
