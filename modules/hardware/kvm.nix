# kvm: AMD or Intel virtualization and microcode, on hosts that state their cpu (or whose facter report does).
{ yen, ... }:
{
  yen.aspects.kvm = {
    at = yen.helpers.hostWhere (s: s.cpu != null);
    nixos =
      {
        host,
        lib,
        config,
        ...
      }:
      {
        boot.kernelModules = [ "kvm-${host.cpu}" ];
        hardware.cpu.${host.cpu}.updateMicrocode =
          lib.mkDefault config.hardware.enableRedistributableFirmware;
      };
  };
}
