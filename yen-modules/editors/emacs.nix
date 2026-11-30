# emacs: generic data kind describing an emacs distribution (`initDir`, `daemon`, `configDots`, `wrapper`, `bootstrap`, `bins`, `fish`).
{
  yen,
  ...
}:
{
  yen.kinds.emacs.fields = {
    initDir = yen.types.maybe yen.types.str;
    daemon = yen.types.opt yen.types.bool false;
    configDots = yen.types.maybe yen.types.str;
    wrapper = yen.types.maybe yen.types.str;
    bootstrap = yen.types.maybe yen.types.str;
    bins = yen.types.opt (yen.types.attrsOf yen.types.str) { };
    fish = yen.types.opt (yen.types.attrsOf yen.types.str) { };
  };
}
