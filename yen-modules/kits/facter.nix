# Native Yen kit `facter`: wires `<dir>/<host>.json` to `hardware.facter.reportPath`.
{
  yen,
  lib,
  ...
}:
{
  yen.kits.facter.roles.default = {
    settings.dir = yen.types.path;
    nixos =
      { host, settings, ... }:
      (
        f:
        lib.optionalAttrs (builtins.pathExists f) {
          hardware.facter.reportPath = f;
        }
      )
        (settings.dir + "/${host.name}.json");
  };
}
