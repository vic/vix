# impermanence: features give the system paths they own on the `persist` sink; a host with `impermanence.enable` bind-mounts them from /nix/persist.
{ yen, lib, ... }:
let
  inherit (yen.lib) opt;
  inherit (import ../topology/_on.nix) linux;
  persist = yen.lib.batteries.nixos.persist {
    from = yen.kinds.host.sinks.persist;
    root = "/nix/persist";
    hideMounts = true;
  };
  # a machine bind-mounts its persist paths only when its impermanence is enabled
  persistWhenEnabled =
    { scope, sinks, ... }@args: lib.optionalAttrs scope.impermanence.enable (persist args);
in
{
  # user and feature entries reach the host (a guest keeps its own: platforms/microvm.nix)
  yen.kinds = linux { persist.nixos = persistWhenEnabled; } // {
    # both gates default off: `enable` = binds only (nothing deleted), `wipeRoot` = initrd root rollback.
    machine.fields.impermanence = {
      enable = opt lib.types.bool false;
      wipeRoot = opt lib.types.bool false;
    };
  };
}
