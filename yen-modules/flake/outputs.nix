# Flake output sinks: checks on root; packages, devShells and formatter per system.
{
  yen,
  ...
}:
{
  yen.kinds.root.sinks.checks = {
    reduce = yen.reduce.merge;
    allowOrphan = true;
    into.out = { checks, ... }: { inherit checks; };
  };

  yen.kinds.system.sinks = {
    packages = {
      reduce = yen.reduce.merge;
      allowOrphan = true;
      into.out =
        { system, packages, ... }:
        {
          packages.${system.name} = packages;
        };
    };
    devshells = {
      reduce = yen.reduce.merge;
      allowOrphan = true;
      into.out =
        { system, devshells, ... }:
        {
          devShells.${system.name} = devshells;
        };
    };
    formatter = {
      reduce = yen.reduce.one;
      allowOrphan = true;
      into.out =
        { system, formatter, ... }:
        {
          formatter.${system.name} = formatter;
        };
    };
  };
}
