# ssh-host: generic data kind of ssh client hosts + Cycle.js proxyJump cycle detector.
{
  lib,
  yen,
  types,
  reduce,
  ...
}:
let
  fwd = types.is (
    v:
    lib.isInt (v.bind.port or null)
    && lib.isString (v.host.address or null)
    && lib.isInt (v.host.port or null)
  ) "ssh port forward";
  hostsTree.instances = yen.kinds.ssh-host;
  jumpsOf =
    hs:
    lib.listToAttrs (
      map (
        h:
        lib.nameValuePair (if h.host != null then h.host else h.name) (
          lib.optionals (h.proxyJump != null) (
            map (j: lib.last (lib.splitString "@" j)) (lib.splitString "," h.proxyJump)
          )
        )
      ) hs
    );
in
{
  yen.kinds.root.spawns.ssh-host = _: yen.ssh-host;
  yen.kinds.root.sinks.ssh-blocks.reduce = reduce.merge;

  yen.kinds.ssh-host.fields = {
    host = types.maybe types.str;
    hostname = types.maybe types.str;
    user = types.maybe types.str;
    proxyJump = types.maybe types.str;
    forwardAgent = types.maybe types.bool;
    controlPersist = types.maybe types.str;
    serverAliveInterval = types.maybe types.int;
    serverAliveCountMax = types.maybe types.int;
    extraOptions = types.opt (types.attrsOf types.str) { };
    setEnv = types.opt (types.attrsOf types.str) { };
    localForwards = types.opt (types.listOf fwd) [ ];
    remoteForwards = types.opt (types.listOf fwd) [ ];
    forwardsServedBy = types.maybe yen.kinds.home;
  };

  # A proxyJump cycle never connects: caught via `yen.lib.graphs.cycles` at eval time!
  yen.aspects.ssh-jumps = {
    at = yen.root;
    cycle =
      { tree, ... }:
      {
        tree = [ hostsTree ];
        errors = map (c: "ssh: proxyJump cycle ${lib.concatStringsSep " -> " c}") (
          yen.lib.graphs.cycles (jumpsOf (tree.select hostsTree))
        );
      };
  };
}
