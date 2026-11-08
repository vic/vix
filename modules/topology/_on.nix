# The same sinks on a group of kinds: `yen.kinds = (import ../topology/_on.nix).machines { ports = sink; };`
# The groups are the kinds of yen.helpers.machines and yen.helpers.linux. A kind cannot copy the sinks of another
# kind (`sinks = yen.kinds.machine.sinks` gives no sink), so each kind of the group gets its own declaration.
let
  on =
    kinds: sinks:
    builtins.listToAttrs (
      map (name: {
        inherit name;
        value.sinks = sinks;
      }) kinds
    );
in
{
  machines = on [
    "host"
    "guest"
    "mac"
  ];
  linux = on [
    "host"
    "guest"
  ];
}
