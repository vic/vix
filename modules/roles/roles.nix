# Roles: aspects that machines and homes derive from their facts; users gate on on-graphical and on-trusted.
{ yen, lib, ... }:
let
  inherit (yen.lib)
    all
    not
    within
    opt
    ;
  inherit (yen.helpers) linuxWhere places;
  # a user under a scope holding the role, with no guest in between that lacks it (a guest is its own machine).
  inRole =
    role:
    all [
      yen.kinds.user
      (within role)
      (not (
        within (all [
          yen.kinds.guest
          (not role)
        ])
      ))
    ];
in
{
  # facts a host or home file states
  yen.kinds.machine.fields.trusted = opt lib.types.bool false;
  yen.kinds.home.fields = {
    trusted = opt lib.types.bool false;
    graphical = opt lib.types.bool false; # a home has no desktops to derive it from
  };

  yen.aspects.graphical.at = [
    (linuxWhere (s: s.desktops != [ ] || s.form == "wsl")) # gui apps, gui dotfiles
    (all [
      yen.kinds.mac
      (s: s.workstation)
    ])
    (all [
      yen.kinds.home
      (s: s.graphical)
    ])
  ];
  yen.aspects.installer.at = linuxWhere (s: s.form == "iso"); # an iso image: no heavy home packages
  # holds vic's secrets: sops, ssh keys
  yen.aspects.trusted.at = all [
    places
    (s: s.trusted)
  ];

  yen.aspects.on-graphical.at = inRole yen.aspects.graphical;
  yen.aspects.on-trusted.at = inRole yen.aspects.trusted;
}
