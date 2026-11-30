# envs: the env kind (a dev environment per system, and per user on a place that lists it).
{
  yen,
  lib,
  inputs,
  ...
}:
let
  inherit (yen.helpers) place;
  onSystem = system: _: { system = yen.system.${system.name}; };
in
{
  yen.kinds.place.fields.envs = yen.types.opt (yen.types.listOf yen.kinds.env) [ ];
  yen.kinds.system.spawns.env = s: lib.mapAttrs (_: onSystem s) yen.env;
  yen.kinds.user.spawns.env =
    s:
    (
      p:
      if p == null then
        { }
      else
        lib.listToAttrs (map (e: lib.nameValuePair e.name (onSystem p.system e)) p.envs)
    )
      (place s);

  yen.kinds.env = {
    fields.system = yen.types.maybe yen.kinds.system;
    sinks.env-packages = {
      reduce = yen.reduce.list;
      into.homeManager =
        { env-packages, ... }:
        {
          home.packages = builtins.concatLists env-packages;
        };
    };
  };

  yen.aspects.devshell = {
    at = yen.at.all [
      yen.kinds.env
      (yen.at.under yen.kinds.system)
    ];
    flake-file.inputs.devshell = {
      url = "github:numtide/devshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    devshells =
      { env, env-packages, ... }:
      {
        ${env.name} = (import inputs.devshell { nixpkgs = env.system.legacyPackages; }).mkShell {
          inherit (env) name;
          packages = builtins.concatLists env-packages;
        };
      };
  };
}
