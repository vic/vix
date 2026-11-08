# ports: the ports a machine's or a user's services listen on. No element reaches a module directly.
# The unique-port invariant and the portsOf and freePort queries read it. A user's ports also go up to
# the fleet `served` sink with their scope, so an ssh tunnel forwards what runs on the far end (vic/sys/ssh.nix).
# An element is a list (one aspect can open many ports): `ports = [ { port = 8787; what = "headroom"; } ];`
{ yen, lib, ... }:
let
  inherit (import ../topology/_on.nix) machines;
  sink = {
    reduce = yen.lib.reduce.elements;
    of = yen.lib.listOf (yen.lib.is (p: lib.isInt (p.port or null) && lib.isString (p.what or null)));
  };
in
{
  yen.kinds = machines { ports = sink; } // {
    user.sinks.ports = sink // {
      served = { ports, ... }: lib.concatMap (e: e.value) ports;
    };
    # entries: each value comes with the user scope that serves it
    fleet.sinks.served.reduce = yen.lib.reduce.elements;
  };
}
