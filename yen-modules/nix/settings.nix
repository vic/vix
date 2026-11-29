# nix-settings: generic `caches` sinks (root + machine), automatic optimise/gc, and nix tuning.
# Declare fleet-specific cachix caches by emitting to `caches` in your fleet's `modules/`.
{
  yen,
  at,
  reduce,
  ...
}:
let
  subUrl = c: c.url or "https://${c.name}.cachix.org";
in
{
  yen.kinds.machine.sinks.caches = {
    reduce = reduce.flat;
    allowOrphan = true;
    into.os =
      { caches, ... }:
      {
        nix.settings = {
          substituters = map subUrl caches;
          trusted-public-keys = map (c: c.publicKey) caches;
        };
      };
  };

  yen.kinds.root.sinks.caches = {
    reduce = reduce.flat;
    into.flake-file =
      { caches, ... }:
      if caches == [ ] then
        { }
      else
        {
          nixConfig = {
            extra-substituters = map subUrl caches;
            extra-trusted-public-keys = map (c: c.publicKey) caches;
          };
        };
  };

  yen.aspects.nix-settings = {
    at = at.anyOf [
      (yen.kinds.host.where { workstation = true; })
      (yen.kinds.host.where { form = yen.form.wsl; })
      (yen.kinds.mac.where { workstation = true; })
    ];
    os =
      { pkgs, config, ... }:
      {
        nix = {
          optimise.automatic = true;
          settings.trusted-users = [
            "root"
            "@wheel"
          ];
          gc = pkgs.lib.optionalAttrs config.nix.enable {
            automatic = true;
            options = "--delete-older-than 7d";
          };
        };
      };
  };

  yen.aspects.nix-tuning = {
    at = yen.kinds.machine;
    os.nix.settings = {
      min-free = 128 * 1024 * 1024;
      max-free = 1024 * 1024 * 1024;
      connect-timeout = 5;
      fallback = true;
      builders-use-substitutes = true;
      log-lines = 25;
    };
  };
}
