# Native Yen kit `dotfiles`: generic `user.sinks.dots` pool linked via live out-of-store symlink
# when a checkout path is configured, or pure store copy otherwise.
{
  yen,
  lib,
  ...
}:
let
  b = builtins;
  inherit (yen.helpers) place;

  resolveCheckout =
    settings: p:
    if p == null then
      null
    else if (p.checkout or null) != null then
      p.checkout
    else if (lib.last p.kind == "host" || lib.last p.kind == "mac") && (p.users or [ ]) != [ ] then
      settings.defaultCheckout
    else
      null;
in
{
  yen.kinds.user.sinks.dots = {
    reduce = yen.reduce.merge;
    of = yen.types.attrsOf yen.types.str;
  };

  yen.kits.dotfiles.roles.user = {
    settings = {
      dir = yen.types.path;
      relPath = yen.types.str;
      defaultCheckout = yen.types.maybe yen.types.str;
    };
    errors =
      { dots, settings, ... }:
      map (p: "dots: missing file `${p}` under `${settings.relPath}`") (
        lib.filter (p: !(b.pathExists (settings.dir + "/${p}"))) (lib.attrValues dots)
      );
    homeManager =
      {
        scope,
        dots,
        settings,
        config,
        lib,
        ...
      }:
      (checkout: {
        home.activation.check-checkout = lib.mkIf (checkout != null) (
          config.lib.dag.entryAfter [ "writeBoundary" ] ''
            if ! test -d "${checkout}/${settings.relPath}"; then
              echo "Missing checkout: ${checkout}/${settings.relPath} (set checkout to where the repo lives)"
              exit 1
            fi
          ''
        );
        home.file = b.mapAttrs (_: path: {
          source =
            if checkout != null then
              config.lib.file.mkOutOfStoreSymlink "${checkout}/${settings.relPath}/${path}"
            else
              b.path {
                path = settings.dir + "/${path}";
                name = "dots-" + b.replaceStrings [ "/" ] [ "-" ] path;
              };
        }) dots;
      })
        (resolveCheckout settings (place scope));
  };
}
