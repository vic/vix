# mordor: workstation with an nvidia card.
{ yen, ... }:
{
  yen.host.mordor = {
    system = yen.system.x86_64-linux;
    users = [ yen.user.vic ];
    trusted = true; # holds vic's secrets
    workstation = true;
    cpu = "amd";
    gpu = "nvidia";
    desktops = [ "xfce" ];
  };

}
