# State versions: a NixOS machine states the release it was installed with (`stateVersion`); macs and homes start
# from a default (a config may set its own).
{ yen, ... }:
let
  default = path: v: { lib, ... }: lib.setAttrByPath path (lib.mkDefault v);
  stateVersion = yen.lib.opt yen.lib.str "25.05";
in
{
  yen.kinds.host.fields.stateVersion = stateVersion;
  yen.kinds.guest.fields.stateVersion = stateVersion;
  yen.aspects.nixos-state = {
    at = yen.helpers.linux;
    nixos = { scope, ... }: { system.stateVersion = scope.stateVersion; };
  };
  yen.aspects.darwin-state = {
    at = yen.kinds.mac;
    darwin = default [ "system" "stateVersion" ] 6;
  };
  yen.aspects.home-state = {
    at = yen.kinds.user;
    homeManager = default [ "home" "stateVersion" ] "25.05";
  };
}
