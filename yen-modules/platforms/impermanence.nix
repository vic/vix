# impermanence: features give system paths on the `persist` sink (inherited by host & guest via `linux`).
{
  yen,
  lib,
  ...
}:
let
  dirsOf = es: lib.concatMap (e: if lib.isString e then [ e ] else e.directories or [ ]) es;
  filesOf = es: lib.concatMap (e: if lib.isString e then [ ] else e.files or [ ]) es;
in
{
  yen.kinds.linux.sinks.persist = {
    reduce = yen.reduce.list;
    allowOrphan = true;
    into.nixos = {
      at = yen.kinds.linux.where { impermanence.enable = true; };
      emit =
        { persist, ... }:
        {
          environment.persistence."/nix/persist" = {
            hideMounts = true;
            directories = dirsOf persist;
            files = filesOf persist;
          };
        };
    };
  };
}
