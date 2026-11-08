# nargun: workstation with KDE and niri.
{ yen, ... }:
{
  yen.host.nargun = {
    system = yen.system.x86_64-linux;
    users = [ yen.user.vic ];
    trusted = true; # holds vic's secrets
    workstation = true;
    cpu = "amd";
    keyboard = "macos";
    desktops = [
      "xfce"
      "kde"
      "niri"
    ];
    layouts = [ "enthium" ];
  };

}
