# Native Yen kit `host-autoinclude`: auto-imports `<hostsDir>/<host>/_nixos/{hardware-configuration,disko}.nix`.
{
  yen,
  lib,
  inputs,
  ...
}:
let
  b = builtins;
in
{
  yen.kits.host-autoinclude.roles.host = {
    settings.hostsDir = yen.types.path;
    flake-file.inputs.disko = {
      url = "github:nix-community/disko";
      flake = false;
    };
    nixos =
      { host, settings, ... }:
      (
        dir:
        lib.optionalAttrs (b.pathExists dir) {
          imports =
            lib.optional (b.pathExists (dir + "/hardware-configuration.nix")) (
              dir + "/hardware-configuration.nix"
            )
            ++ lib.optionals (b.pathExists (dir + "/disko.nix")) [
              (dir + "/disko.nix")
              "${inputs.disko}/module.nix"
            ];
        }
      )
        (settings.hostsDir + "/${host.name}/_nixos");
  };
}
