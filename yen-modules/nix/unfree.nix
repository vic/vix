# Unfree: any scope allows unfree packages by name; machines inherit `unfree` via `machine`!
{
  yen,
  lib,
  ...
}:
let
  names = {
    reduce = yen.reduce.flat;
    allowOrphan = true;
    of = yen.types.listOf yen.types.str;
  };
  accept =
    { unfree, ... }:
    {
      nixpkgs.config = lib.optionalAttrs (unfree != [ ]) {
        allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) unfree;
      };
    };
in
{
  yen.kinds.machine.sinks.unfree = names;
  yen.kinds.vim.sinks.unfree = names;
  yen.kinds.user.sinks.unfree = names // {
    intoParent.unfree = {
      at = yen.at.parent yen.kinds.machine;
      emit = { unfree, ... }: unfree;
    };
  };

  yen.aspects.unfree-machine = {
    at = yen.kinds.machine;
    os = accept;
  };

  yen.aspects.unfree-user = {
    at = yen.kinds.user;
    homeManager = accept;
  };
}
