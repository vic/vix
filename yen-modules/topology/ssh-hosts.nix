# ssh-host: generic data kind of ssh client hosts + Cycle.js proxyJump cycle detector.
{
  lib,
  yen,
  ...
}:
let
  fwd = yen.types.is (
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
  yen.kinds.root.sinks.ssh-blocks.reduce = yen.reduce.merge;

  yen.kinds.ssh-host.fields = {
    host = yen.types.maybe yen.types.str;
    hostname = yen.types.maybe yen.types.str;
    user = yen.types.maybe yen.types.str;
    proxyJump = yen.types.maybe yen.types.str;
    forwardAgent = yen.types.maybe yen.types.bool;
    controlPersist = yen.types.maybe yen.types.str;
    serverAliveInterval = yen.types.maybe yen.types.int;
    serverAliveCountMax = yen.types.maybe yen.types.int;
    extraOptions = yen.types.opt (yen.types.attrsOf yen.types.str) { };
    setEnv = yen.types.opt (yen.types.attrsOf yen.types.str) { };
    localForwards = yen.types.opt (yen.types.listOf fwd) [ ];
    remoteForwards = yen.types.opt (yen.types.listOf fwd) [ ];
    forwardsServedBy = yen.types.maybe yen.kinds.home;
  };

  # A proxyJump cycle never connects: caught via `yen.graphs.cycles` at eval time!
  yen.aspects.ssh-jumps = {
    at = yen.root;
    cycle =
      { tree, ... }:
      {
        tree = [ hostsTree ];
        errors = map (c: "ssh: proxyJump cycle ${lib.concatStringsSep " -> " c}") (
          yen.graphs.cycles (jumpsOf (tree.select hostsTree))
        );
      };
  };
}
