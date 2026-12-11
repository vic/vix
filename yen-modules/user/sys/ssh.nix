# sys-ssh: generic `ssh-block` emitter (from `yen.kinds.ssh-host` + auto-forwarded `served` ports)
# and opt-in `sys-ssh-client` (programs.ssh ControlMaster + ssh-blocks + Linux ssh-agent).
{ yen, lib, ... }:
let
  servedForwards =
    served: home:
    map
      (p: {
        bind.port = 10000 + p.port;
        host.address = "127.0.0.1";
        host.port = p.port;
      })
      (
        lib.concatMap (e: e.value.entries or (if lib.isList e.value then e.value else [ e.value ])) (
          lib.filter (
            e: lib.hasPrefix "home:${home.name}/" e.from || lib.hasInfix "/home:${home.name}/" e.from
          ) served
        )
      );

  directive =
    served: h:
    {
      HostName = h.hostname;
      User = h.user;
      ProxyJump = h.proxyJump;
      ForwardAgent = h.forwardAgent;
      ControlPersist = h.controlPersist;
      ServerAliveInterval = h.serverAliveInterval;
      ServerAliveCountMax = h.serverAliveCountMax;
      SetEnv = h.setEnv;
      LocalForward =
        h.localForwards
        ++ lib.optionals (h.forwardsServedBy != null) (servedForwards served h.forwardsServedBy);
      RemoteForward = h.remoteForwards;
    }
    // h.extraOptions;
in
{
  yen.aspects.ssh-block = {
    at = yen.kinds.ssh-host;
    ssh-blocks =
      {
        ssh-host,
        served ? [ ],
        ...
      }:
      {
        ${ssh-host.name} = lib.filterAttrs (_: v: v != null && v != [ ] && v != { }) (
          directive served ssh-host
        );
      };
  };

  yen.aspects.sys-ssh-client = {
    homeManager =
      { ssh-blocks, ... }:
      {
        programs.ssh = {
          enable = true;
          enableDefaultConfig = false;
          includes = [ "~/.ssh/config.local" ];
          settings = {
            "*" = {
              ControlMaster = "auto";
              ControlPath = "~/.ssh/socket-%r@%h:%p";
              ControlPersist = "10m";
              AddKeysToAgent = "yes";
            };
          }
          // ssh-blocks;
        };
      };
    homeLinux.services.ssh-agent.enable = true;
  };
}
