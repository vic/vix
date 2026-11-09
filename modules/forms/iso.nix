# installer-base: the iso image base (installer cd) plus live-session users, on iso hosts.
{ yen, ... }:
{
  yen.aspects.installer-base = {
    at = yen.aspects.installer; # the role (roles/roles.nix): a linux machine with form iso
    nixos =
      {
        lib,
        modulesPath,
        config,
        ...
      }:
      {
        imports = [ "${toString modulesPath}/installer/cd-dvd/installation-cd-base.nix" ];

        users.users.nixos.uid = 1001;

        isoImage.edition = lib.mkDefault config.networking.hostName;
        networking.wireless.enable = lib.mkImageMediaOverride false;
      };
  };

  # the live session's users: home partition by label, fixed uid.
  yen.aspects.installer-user = {
    at = yen.lib.all [
      yen.kinds.user
      (yen.lib.within yen.aspects.installer-base)
    ];
    account.uid = 1000;
    os =
      { user, ... }:
      {
        lib.isoFileSystems."/home/${user.name}" = {
          device = "/dev/disk/by-label/${user.name}";
          fsType = "ext4";
        };
      };
  };
}
