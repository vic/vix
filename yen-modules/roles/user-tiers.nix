# Reusable user tier aspects: attach `user.headless` via `use` (or a kit role) on any user,
# and Yen derives `user.gui`, `user.full`, and `user.secrets` automatically by Datalog!
{
  yen,
  ...
}:
{
  yen.aspects.user = {
    # Opt-in base tier: activates only on users that `use` it (never forced globally).
    headless = { };

    # Graphical tier: active only when the enclosing place is `graphical`.
    gui.at = yen.at.all [
      yen.aspects.user.headless
      yen.aspects.on-graphical
    ];

    # Full tier: active everywhere except inside ISO installers.
    full.at = yen.at.all [
      yen.aspects.user.headless
      (yen.at.not (yen.at.under yen.aspects.installer))
    ];

    # Secrets tier: active only when the enclosing place is `trusted`.
    secrets.at = yen.at.all [
      yen.aspects.user.headless
      yen.aspects.on-trusted
    ];
  };
}
