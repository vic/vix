# Reusable user tier aspects: attach `user-headless` via `use` (or a kit role) on any user,
# and Yen derives `user-gui`, `user-full`, and `user-secrets` automatically by Datalog!
{
  yen,
  at,
  ...
}:
{
  # Opt-in base tier: activates only on users that `use` it (never forced globally).
  yen.aspects.user-headless = { };

  # Graphical tier: active only when the enclosing place is `graphical`.
  yen.aspects.user-gui.at = at.all [
    yen.aspects.user-headless
    yen.aspects.on-graphical
  ];

  # Full tier: active everywhere except inside ISO installers.
  yen.aspects.user-full.at = at.all [
    yen.aspects.user-headless
    (at.not (at.under yen.aspects.installer))
  ];

  # Secrets tier: active only when the enclosing place is `trusted`.
  yen.aspects.user-secrets.at = at.all [
    yen.aspects.user-headless
    yen.aspects.on-trusted
  ];
}
