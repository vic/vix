# Native Yen kit `rdesk`: two-role remote desktop kit (`server` on host, `client` on user).
{
  yen,
  ...
}:
let
  defaultPorts = [
    24800
    6568
    50001
  ];
in
{
  yen.kits.rdesk.roles = {
    server = {
      settings.ports = yen.types.opt (yen.types.listOf yen.types.port) defaultPorts;
      unfree = [ "anydesk" ];
      ports =
        { settings, ... }:
        map (port: {
          inherit port;
          what = "rdesk";
        }) settings.ports;
      nixos =
        { pkgs, settings, ... }:
        {
          environment.systemPackages = [ pkgs.anydesk ];
          networking.firewall = {
            enable = true;
            allowedTCPPorts = settings.ports;
            allowedUDPPorts = settings.ports;
          };
        };
    };

    client = {
      homeManager =
        { pkgs, ... }:
        {
          home.packages = [ pkgs.gsocket ];
        };
      homeLinux =
        { pkgs, ... }:
        {
          home.packages = [
            pkgs.kdePackages.krdc
            pkgs.xpra
          ];
        };
    };
  };
}
