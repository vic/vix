# frodo opencc: instantiates the reusable `yen.kits.ai-opencc` kit on users under `frodo`.
{ yen, ... }:
{
  yen.assemblies.frodo-opencc = yen.kits.ai-opencc {
    user = {
      at = yen.at.all [
        yen.kinds.user
        (yen.at.under yen.host.frodo)
      ];
      settings.port = 9898;
    };
  };
}
