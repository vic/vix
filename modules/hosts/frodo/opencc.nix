# frodo opencc: instantiates the reusable `yen.kits.ai-opencc` kit on users under `frodo`.
{ yen, at, ... }:
{
  yen.assemblies.frodo-opencc = yen.kits.ai-opencc {
    user = {
      at = at.all [
        yen.kinds.user
        (at.under yen.host.frodo)
      ];
      settings.port = 9898;
    };
  };
}
