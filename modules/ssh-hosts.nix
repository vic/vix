# Vic's SSH client hosts (`yen.kinds.ssh-host` schema + cycle guard live in `yen-modules/topology/ssh-hosts.nix`).
{ yen, ... }:
let
  vini = {
    hostname = "bitstream.ts.json64.dev";
    proxyJump = "vic@vpn.json64.dev";
    forwardAgent = true;
    controlPersist = "no";
  };
  local = port: {
    bind.port = port;
    host.address = "127.0.0.1";
    host.port = port;
  };
in
{
  yen.ssh-host.edge = {
    host = "edge";
    hostname = "192.168.192.168";
  };
  yen.ssh-host.vini = vini // {
    user = "vic";
  };
  yen.ssh-host.vini-tunnel = vini // {
    user = "vic";
    forwardsServedBy = yen.home.bitstream;
  };
  yen.ssh-host."uptermd.upterm.dev" = {
    forwardAgent = true;
    serverAliveInterval = 10;
    serverAliveCountMax = 6;
    extraOptions.ControlPath = "~/.ssh/upterm-%C";
    setEnv.TERM = "xterm-256color";
    localForwards = [
      (local 8000)
      (local 5900)
    ];
    remoteForwards = [ (local 5000) ];
  };
}
