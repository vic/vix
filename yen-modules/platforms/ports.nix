# ports: service ports per machine/user (inherited via `machine`), forwarded to root `served` for SSH tunnels.
{
  yen,
  lib,
  ...
}:
let
  sink = {
    reduce = yen.reduce.elements;
    allowOrphan = true;
    of = yen.types.listOf (
      yen.types.is (p: lib.isInt (p.port or null) && lib.isString (p.what or null)) "port entry"
    );
  };
in
{
  yen.kinds.machine.sinks.ports = sink;
  yen.kinds.user.sinks.ports = sink // {
    into.served = { ports, ... }: { entries = lib.concatMap (e: e.value) ports; };
  };
  yen.kinds.root.sinks.served = {
    reduce = yen.reduce.elements;
    allowOrphan = true;
  };
}
