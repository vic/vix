# flake-file: root sink evaluating `flake-file` emissions into `write-flake`, `write-lock`, and `checks.<sys>.flake-file`.
{
  yen,
  reduce,
  lib,
  inputs,
  ...
}:
let
  pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;
  evalFlakeFile =
    flake-file:
    lib.evalModules {
      specialArgs = { inherit inputs; };
      modules = [
        inputs.flake-file.flakeModules.flake
        { inherit flake-file; }
      ];
    };
in
{
  yen.kinds.root.sinks.flake-file = {
    reduce = reduce.merge;
    into.out =
      { flake-file, ... }:
      (e: {
        packages.x86_64-linux = {
          write-flake = e.config.flake-file.apps.write-flake pkgs;
          write-lock = e.config.flake-file.apps.write-lock pkgs;
        };
        checks.x86_64-linux.flake-file = e.config.flake-file.check-flake-file pkgs;
      })
        (evalFlakeFile flake-file);
  };

  yen.aspects.flake-file-inputs = {
    at = yen.root;
    flake-file.inputs = {
      yen.url = "github:vic/yen";
      flake-file.url = "github:vic/flake-file";
    };
  };
}
