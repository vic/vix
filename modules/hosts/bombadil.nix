# bombadil: the USB installer image (installer base comes from the installer role).
{ yen, ... }:
{
  yen.host.bombadil = {
    system = yen.system.x86_64-linux;
    stateVersion = "26.05";
    users = [ yen.user.vic ];
    trusted = true; # holds vic's secrets
    form = "iso";
    workstation = true;
    cpu = "intel";
    wifi = "broadcom";
    keyboard = "macos";
    firmware = "all";
    desktops = [ "xfce" ];
  };
}
