# Roles: 100% pure-Nix Datalog selectors (zero lambda predicates, zero string enums!).
{
  yen,
  ...
}:
{
  yen.aspects.graphical.at = yen.at.anyOf [
    (yen.kinds.host.where { desktops = yen.at.nonEmpty; })
    (yen.kinds.host.where { form = yen.form.wsl; })
    (yen.kinds.mac.where { workstation = true; })
    (yen.kinds.home.where { graphical = true; })
  ];

  yen.aspects.installer.at = yen.kinds.host.where { form = yen.form.iso; };

  yen.aspects.trusted.at = yen.kinds.place.where { trusted = true; };

  yen.aspects.on-graphical.at = yen.at.all [
    yen.kinds.user
    (yen.at.nearest yen.kinds.place yen.aspects.graphical)
  ];

  yen.aspects.on-trusted.at = yen.at.all [
    yen.kinds.user
    (yen.at.nearest yen.kinds.place yen.aspects.trusted)
  ];
}
