# autologin: the display manager logs in the user a host names. The user must live on that host.
{ yen, lib, ... }:
{
  yen.kinds.host.fields.autologin = yen.lib.maybe yen.kinds.user;
  yen.aspects.autologin = {
    at = yen.helpers.hostWhere (s: s.autologin != null);
    errors =
      { host, ... }:
      lib.optional (
        !lib.any (yen.lib.same host.autologin) host.users
      ) "autologin: ${host.name} logs in ${host.autologin.name}, who has no account there";
    nixos =
      { host, ... }:
      {
        services.displayManager.autoLogin = {
          enable = true;
          user = host.autologin.name;
        };
        # the display manager owns tty1: https://github.com/NixOS/nixpkgs/issues/103746#issuecomment-945091229
        systemd.services."getty@tty1".enable = false;
        systemd.services."autovt@tty1".enable = false;
      };
  };
}
