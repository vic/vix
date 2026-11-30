# frodo agcc: instantiates the reusable `yen.kits.ai-agcc` kit on users under `frodo`.
{ yen, ... }:
{
  yen.assemblies.frodo-agcc = yen.kits.ai-agcc {
    user = {
      at = yen.at.all [
        yen.kinds.user
        (yen.at.under yen.host.frodo)
      ];
      settings.port = 9899;
    };
  };
}
