# Niri session: the compositor, its helpers, and the keyring it expects.
{ yen, ... }:
{
  yen.aspects.niri-desktop = {
    at = yen.kinds.host.where { desktops = yen.at.contains yen.desktop.niri; };
    nixos =
      { lib, pkgs, ... }:
      {
        programs.niri.enable = true;
        services.displayManager.defaultSession = lib.mkForce "niri";
        environment.systemPackages = lib.attrVals [
          "gnome-keyring"
          "brightnessctl"
          "swaybg"
          "fuzzel"
          "xwayland-satellite"
          "grim"
          "slurp"
        ] pkgs;
      };
  };
}
