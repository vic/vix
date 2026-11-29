# sys-desktop-tools: opt-in Linux GUI disk and clipboard utilities.
{
  yen.aspects.sys-desktop-tools = {
    homeLinux =
      { pkgs, ... }:
      {
        home.packages = [
          pkgs.gparted
          pkgs.gnome-disk-utility
          pkgs.wl-clipboard-rs
        ];
      };
  };
}
