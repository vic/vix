# People: generic `user` kind (identity, login shell, VCS handles, admin) and user sinks.
{
  yen,
  lib,
  ...
}:
let
  list = {
    reduce = yen.reduce.flat;
    of = yen.types.listOf yen.types.str;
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
      fullName = yen.types.str;
      email = yen.types.str;
      shell = yen.types.maybe yen.types.str;
      admin = yen.types.opt yen.types.bool false;
      githubUser = yen.types.maybe yen.types.str;
      gitlabUser = yen.types.maybe yen.types.str;
      sshSigningKey = yen.types.opt yen.types.str "~/.ssh/id_ed25519.pub";
    };
    sinks = {
      fish-functions.reduce = yen.reduce.merge;
      git-ignores = list;
      claude-allow = sorted;
    };
  };
}
