# People: generic `user` kind (identity, login shell, VCS handles, admin) and user sinks.
{
  types,
  reduce,
  lib,
  ...
}:
let
  list = {
    reduce = reduce.flat;
    of = types.listOf types.str;
  };
  sorted = {
    reduce = es: {
      value = lib.sort lib.lessThan (lib.unique (lib.concatMap (e: e.value) es));
      errors = [ ];
    };
    inherit (list) of;
  };
in
{
  yen.kinds.user = {
    fields = {
      fullName = types.str;
      email = types.str;
      shell = types.maybe types.str;
      admin = types.opt types.bool false;
      githubUser = types.maybe types.str;
      gitlabUser = types.maybe types.str;
      sshSigningKey = types.opt types.str "~/.ssh/id_ed25519.pub";
    };
    sinks = {
      fish-functions.reduce = reduce.merge;
      git-ignores = list;
      claude-allow = sorted;
    };
  };
}
