# vic's feature tiers: vic/* features gate on them (`at = yen.aspects.vic.<tier>`).
{
  yen,
  ...
}:
{
  yen.aspects.vic = {
    headless.at = yen.user.vic;
    gui.at = yen.at.all [
      yen.aspects.vic.headless
      yen.aspects.on-graphical
    ];
    full.at = yen.at.all [
      yen.aspects.vic.headless
      (yen.at.not (yen.at.under yen.aspects.installer))
    ];
    secrets.at = yen.at.all [
      yen.aspects.vic.headless
      yen.aspects.on-trusted
    ];
  };
}
