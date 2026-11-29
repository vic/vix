# frodo agcc: instantiates the reusable `yen.kits.ai-agcc` kit on users under `frodo`.
{ yen, at, ... }:
{
  yen.assemblies.frodo-agcc = yen.kits.ai-agcc {
    user = {
      at = at.all [
        yen.kinds.user
        (at.under yen.host.frodo)
      ];
      settings.port = 9899;
    };
  };
}
