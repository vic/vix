# release-images: generic Cycle.js component automatically exporting `<host>-iso` and `<host>-wsl` packages
# for every host whose `form` is `yen.form.iso` or `yen.form.wsl` on that system!
{
  yen,
  lib,
  ...
}:
let
  isoHosts.scopes = yen.kinds.host.where { form = yen.form.iso; };
  wslHosts.scopes = yen.kinds.host.where { form = yen.form.wsl; };
in
{
  yen.aspects.release-images = {
    at = yen.kinds.system;
    cycle =
      {
        system,
        tree,
        out,
        ...
      }:
      (onSys: {
        tree = [
          isoHosts
          wslHosts
        ];
        packages =
          lib.listToAttrs (
            map (h: {
              name = "${h.name}-iso";
              value = out.nixosConfigurations.${h.name}.config.system.build.isoImage;
            }) (onSys (tree.select isoHosts))
          )
          // lib.listToAttrs (
            map (h: {
              name = "${h.name}-wsl";
              value = out.nixosConfigurations.${h.name}.config.system.build.tarballBuilder;
            }) (onSys (tree.select wslHosts))
          );
      })
        (lib.filter (h: yen.lib.same h.system system.ref));
  };
}
