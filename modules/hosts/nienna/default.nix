# nienna: Intel macbook workstation.
{ yen, ... }:
{
  yen.host.nienna = {
    system = yen.system.x86_64-linux;
    users = [ yen.user.vic ];
    trusted = true; # holds vic's secrets
    workstation = true;
    cpu = "intel";
    wifi = "broadcom";
    keyboard = "macos";
    desktops = [ "xfce" ];
  };

}
