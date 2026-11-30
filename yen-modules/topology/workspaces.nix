# Workspaces: generic data kind for isolated virtiofs guest workspaces on a host.
{
  yen,
  ...
}:
{
  yen.kinds.workspace.fields = {
    repo = yen.types.str;
    on = yen.kinds.host;
    users = yen.types.opt (yen.types.listOf yen.kinds.user) [ ];
  };
  yen.kinds.guest.fields.workspace = yen.types.maybe yen.kinds.workspace;

  yen.aspects.workspace-share = {
    at = yen.kinds.guest.where { workspace = yen.at.exists; };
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
