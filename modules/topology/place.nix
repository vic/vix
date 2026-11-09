# Places: where a user's home lives. A machine (host, guest, mac) or a standalone home is a place: `place` is the data
# kind both copy their shared fields from, and `yen.helpers.place` finds the nearest one above a scope.
{ yen, lib, ... }:
let
  inherit (yen.lib) opt;
in
{
  yen.kinds.place.fields = {
    system = yen.kinds.system;
    channel = opt yen.kinds.channel yen.channel.unstable;
    trusted = opt lib.types.bool false; # holds vic's secrets: the `trusted` role (roles/roles.nix)
  };
}
