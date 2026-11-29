# emacs: generic data kind describing an emacs distribution (`initDir`, `daemon`, `configDots`, `wrapper`, `bootstrap`, `bins`, `fish`).
{
  types,
  ...
}:
{
  yen.kinds.emacs.fields = {
    initDir = types.maybe types.str;
    daemon = types.opt types.bool false;
    configDots = types.maybe types.str;
    wrapper = types.maybe types.str;
    bootstrap = types.maybe types.str;
    bins = types.opt (types.attrsOf types.str) { };
    fish = types.opt (types.attrsOf types.str) { };
  };
}
