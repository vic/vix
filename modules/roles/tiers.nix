# vic's feature tiers: vic/* features gate on them (`at = yen.aspects.vic-<tier>`).
{
  yen,
  ...
}:
{
  yen.aspects.vic-headless.at = yen.user.vic;
  yen.aspects.vic-gui.at = yen.at.all [
    yen.aspects.vic-headless
    yen.aspects.on-graphical
  ];
  yen.aspects.vic-full.at = yen.at.all [
    yen.aspects.vic-headless
    (yen.at.not (yen.at.under yen.aspects.installer))
  ];
  yen.aspects.vic-secrets.at = yen.at.all [
    yen.aspects.vic-headless
    yen.aspects.on-trusted
  ];
}
