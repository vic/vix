# secret: generic sops secret data kind and `{user,host}.sinks.secrets` sinks.
# Instantiate fleet secrets and wire `yen.kits.sops-secrets` in your fleet's `modules/`.
{
  yen,
  types,
  reduce,
  lib,
  inputs,
  ...
}:
{
  yen.kinds.secretFormat = { };
  yen.secretFormat.binary = { };

  yen.kinds.root.spawns.secret = _: yen.secret;
  yen.kinds.root.sinks.sops.reduce = reduce.merge;

  yen.aspects.secret-data = {
    at = yen.kinds.secret;
    sops =
      { secret, ... }:
      {
        ${secret.name} = {
          inherit (secret)
            sopsKey
            format
            sopsFile
            sopsPath
            deploy
            ;
        };
      };
  };

  yen.kinds.secret.fields = {
    sopsKey = types.str;
    format = types.maybe yen.kinds.secretFormat;
    sopsFile = types.maybe types.path;
    sopsPath = types.maybe types.str;
    deploy = types.opt types.bool true;
  };

  yen.kinds.user.sinks.secrets = {
    reduce = reduce.flat;
    of = types.listOf yen.kinds.secret;
  };

  yen.kinds.host.sinks.secrets = {
    reduce = reduce.flat;
    of = types.listOf yen.kinds.secret;
    into.nixos =
      { secrets, sops, ... }:
      lib.optionalAttrs (secrets != [ ]) {
        imports = [ inputs.sops-nix.nixosModules.sops ];
        sops.secrets = yen.helpers.sopsSecrets sops secrets;
      };
  };
}
