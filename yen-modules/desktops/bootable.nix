# bootable: systemd-boot, parameterized locale/timeZone/xkb, and pipewire on workstation hosts.
{ yen, ... }:
{
  yen.aspects.bootable = {
    at = yen.kinds.host.where { workstation = true; };
    nixos =
      {
        host,
        lib,
        modulesPath,
        ...
      }:
      {
        imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

        boot.loader.systemd-boot.enable = true;
        boot.loader.efi.canTouchEfiVariables = true;
        powerManagement.enable = true;

        networking.useDHCP = lib.mkDefault true;

        i18n.defaultLocale = lib.mkDefault host.locale;
        time.timeZone = lib.mkDefault host.timeZone;

        services.xserver.enable = true;
        services.xserver.xkb = {
          layout = lib.mkDefault host.xkbLayout;
          variant = lib.mkDefault host.xkbVariant;
        };

        security.rtkit.enable = true;
        services.pipewire = {
          enable = true;
          alsa.enable = true;
          alsa.support32Bit = true;
          pulse.enable = true;
        };
      };
  };
}
