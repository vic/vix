# home-manager: isolated standalone `home` kind (`yen.cycle.block` blocks OS sinks while letting root sinks pass open-world),
# `homeManager` + `homeLinux`/`homeDarwin` sinks, and pure-Datalog `yen.at.nearest` platform selectors.
{
  yen,
  lib,
  ...
}:
let
  inherit (yen.helpers) place;
in
{
  yen.kinds.home = {
    extends = yen.kinds.place;
    intercept = [
      (yen.cycle.block [
        yen.kinds.machine.sinks.os
        yen.kinds.linux.sinks.nixos
        yen.kinds.mac.sinks.darwin
        yen.kinds.linux.sinks.persist
        yen.kinds.machine.sinks.caches
        yen.kinds.machine.sinks.nix-features
        yen.kinds.machine.sinks.ports
        yen.kinds.machine.sinks.unfree
        yen.kinds.host.sinks.primary-user
        yen.kinds.mac.sinks.primary-user
        yen.kinds.mac.sinks.login-shells
        yen.kinds.host.sinks.secrets
      ])
    ];
    fields = {
      user = yen.kinds.user;
      on = yen.types.maybe yen.kinds.host;
      graphical = yen.types.opt yen.types.bool false;
    };
    spawns.user = s: { ${s.user.name} = s.user; };
  };

  yen.kinds.host.spawns.home = yen.pointing yen.kinds.home.fields.on yen.home;

  yen.kinds.user.sinks = {
    homeManager = {
      at = yen.at.under yen.kinds.place;
      reduce = yen.reduce.modules;
      allowOrphan = true;
      intoParent.os =
        { user, homeManager, ... }:
        {
          home-manager.users.${user.name}.imports = homeManager;
        };
      into.out =
        {
          user,
          scope,
          homeManager,
          ...
        }:
        (
          p:
          lib.optionalAttrs
            (p != null && (lib.last p.kind == "home" || (lib.last p.kind != "mac" && !(yen.home ? ${p.name}))))
            {
              homeConfigurations."${user.name}@${p.name}" = p.channel.home-manager.lib.homeManagerConfiguration {
                pkgs = yen.helpers.pkgsOf p;
                modules = homeManager;
              };
            }
        )
          (place scope);
    };
    homeLinux = {
      at = yen.aspects.on-linux;
      reduce = yen.reduce.modules;
      allowOrphan = true;
      into.homeManager = { homeLinux, ... }: yen.many homeLinux;
    };
    homeDarwin = {
      at = yen.aspects.on-darwin;
      reduce = yen.reduce.modules;
      allowOrphan = true;
      into.homeManager = { homeDarwin, ... }: yen.many homeDarwin;
    };
  };

  yen.aspects.hm-nixos = {
    at = yen.at.all [
      yen.kinds.linux
      (yen.at.has yen.kinds.user)
    ];
    nixos = { scope, ... }: { imports = [ scope.channel.home-manager.nixosModules.home-manager ]; };
  };

  yen.aspects.hm-darwin = {
    at = yen.at.all [
      yen.kinds.mac
      (yen.at.has yen.kinds.user)
    ];
    darwin = { mac, ... }: { imports = [ mac.channel.home-manager.darwinModules.home-manager ]; };
  };

  yen.aspects.on-linux.at = yen.at.all [
    yen.kinds.user
    (yen.at.nearest yen.kinds.place (yen.kinds.place.where { system.darwin = false; }))
  ];
  yen.aspects.on-darwin.at = yen.at.all [
    yen.kinds.user
    (yen.at.nearest yen.kinds.place (yen.kinds.place.where { system.darwin = true; }))
  ];
}
