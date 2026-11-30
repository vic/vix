# Places: base kind extended by both `machine` (`host`, `guest`, `mac`) and standalone `home`.
{
  yen,
  ...
}:
{
  yen.kinds.place.fields = {
    system = yen.kinds.system;
    channel = yen.types.opt yen.kinds.channel yen.channel.unstable;
    trusted = yen.types.opt yen.types.bool false; # holds user secrets: the `trusted` role (roles/roles.nix)
    checkout = yen.types.maybe yen.types.str; # live repo checkout path for out-of-store dotfiles and NH_FILE
  };
}
