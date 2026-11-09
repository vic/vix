# gnome-desktop: GDM and GNOME, on hosts that list gnome.
{ yen, ... }:
{
  yen.aspects.gnome-desktop = {
    at = yen.helpers.hostWhere (s: builtins.elem "gnome" s.desktops);
    nixos = {
      services.xserver.displayManager.gdm.enable = true;
      services.xserver.desktopManager.gnome.enable = true;
    };
  };
}
