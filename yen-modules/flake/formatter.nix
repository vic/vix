# Formatter: composable `treefmt` sink per system (`reduce.modules`), emitting `formatter.<sys>` and `checks.<sys>.fmt`.
{
  yen,
  reduce,
  inputs,
  ...
}:
let
  evalTreefmt =
    system: treefmt:
    inputs.treefmt-nix.lib.evalModule system.legacyPackages {
      imports = treefmt;
    };
in
{
  yen.kinds.system.sinks.treefmt = {
    reduce = reduce.modules;
    into = {
      formatter = { system, treefmt, ... }: (evalTreefmt system treefmt).config.build.wrapper;
      checks =
        { system, treefmt, ... }:
        {
          ${system.name}.fmt = (evalTreefmt system treefmt).config.build.check inputs.self;
        };
    };
  };

  yen.aspects.formatter = {
    at = yen.kinds.system;
    flake-file.inputs.treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    treefmt = {
      projectRootFile = "flake.nix";
      programs = {
        nixfmt.enable = true;
        nixfmt.excludes = [ ".direnv" ];
        deadnix.enable = true;
        deadnix.no-lambda-pattern-names = true; # Yen selects module args by name
        fish_indent.enable = true;
        kdlfmt.enable = true;
        stylua.enable = true;
      };
      settings.global.excludes = [
        "flake.lock"
        ".envrc"
        "**/.gitignore"
      ];
    };
  };
}
