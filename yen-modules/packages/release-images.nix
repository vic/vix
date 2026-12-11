# release-images: generic Cycle.js component automatically exporting `<host>-iso` and `<host>-wsl` packages
# for every host whose `form` is `yen.form.iso` or `yen.form.wsl` on that system!
{
  yen,
  lib,
  ...
}:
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
        packages =
          lib.listToAttrs (
            map (h: {
              name = "${h.name}-iso";
              value = out.nixosConfigurations.${h.name}.config.system.build.isoImage;
            }) (onSys (tree.scopes (yen.kinds.host.where { form = yen.form.iso; })))
          )
          // lib.listToAttrs (
            map (h: {
              name = "${h.name}-wsl";
              value = out.nixosConfigurations.${h.name}.config.system.build.tarballBuilder;
            }) (onSys (tree.scopes (yen.kinds.host.where { form = yen.form.wsl; })))
          );
      })
        (lib.filter (h: yen.same h.system system.ref));
  };
}
