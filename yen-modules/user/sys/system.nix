# sys-hm-cli: opt-in home-manager CLI and NH_FILE pointing at the live checkout (or flake source).
{ yen, inputs, ... }:
{
  yen.aspects.sys-hm-cli = {
    homeLinux =
      { pkgs, scope, ... }:
      (checkout: {
        home.packages = [ pkgs.home-manager ];
        home.sessionVariables.NH_FILE = if checkout != null then checkout else inputs.self;
      })
        ((yen.helpers.place scope).checkout or null);
  };
}
