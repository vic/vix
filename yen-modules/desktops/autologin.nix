# autologin: the display manager logs in the user a host names. The user must live on that host.
{
  yen,
  ...
}:
{
  yen.kinds.host.fields.autologin = yen.types.maybe yen.kinds.user;

  yen.aspects.autologin = {
    at = yen.kinds.host.where { autologin = yen.at.exists; };
    invariant =
      { H, U }:
      {
        bad = H;
        message = "autologin user must have an account on that host (`host.users`)";
        pos = [
          (yen.facts.has yen.aspects.autologin H)
          (yen.facts.host.autologin H U)
        ];
        neg = [ (yen.facts.host.users H U) ];
      };
    nixos =
      { host, ... }:
      {
        services.displayManager.autoLogin = {
          enable = true;
          user = host.autologin.name;
        };
        systemd.services."getty@tty1".enable = false;
        systemd.services."autovt@tty1".enable = false;
      };
  };
}
