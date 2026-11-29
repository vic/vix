# Workspaces: generic data kind for isolated virtiofs guest workspaces on a host.
{
  yen,
  at,
  types,
  ...
}:
{
  yen.kinds.workspace.fields = {
    repo = types.str;
    on = yen.kinds.host;
    users = types.opt (types.listOf yen.kinds.user) [ ];
  };
  yen.kinds.guest.fields.workspace = types.maybe yen.kinds.workspace;

  yen.aspects.workspace-share = {
    at = yen.kinds.guest.where { workspace = at.exists; };
    nixos =
      { guest, ... }:
      {
        microvm.shares = [
          {
            source = guest.workspace.repo;
            mountPoint = guest.workspace.repo;
            tag = "ws-${guest.name}";
            proto = "virtiofs";
          }
        ];
      };
  };
}
