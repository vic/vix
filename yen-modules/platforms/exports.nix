# exports: expose any user's home configuration as `homeModules.<name>` for external flakes.
{
  yen,
  ...
}:
{
  yen.kinds.root.spawns.export = _: yen.export;
  yen.kinds.export = {
    fields.user = yen.kinds.user;
    spawns.user = s: { ${s.user.name} = s.user; };
    sinks.homeManager = {
      reduce = yen.reduce.modules;
      into.out =
        { export, homeManager, ... }:
        {
          homeModules.${export.name}.imports = homeManager;
        };
    };
  };
}
