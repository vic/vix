# Machines: the data kind host, guest and mac copy their fields from. A host also has the hardware facts that
# hardware aspects key on: a guest is a virtual machine and a mac is a darwin machine, so neither has them.
{ yen, lib, ... }:
let
  inherit (yen.lib) opt maybe derive;
  inherit (yen.lib) listOf enum;
  # the nixos-facter report of a host with hosts/_facter/<name>.json (null otherwise): the dir of assembly hardware (kits/hardware.nix)
  facter =
    h:
    let
      f = ../hosts/_facter + "/${h.name}.json";
    in
    if builtins.pathExists f then (builtins.fromJSON (builtins.readFile f)).hardware else null;
  vendors = {
    AuthenticAMD = "amd";
    GenuineIntel = "intel";
  };
  facterCpu =
    h:
    let
      v = if facter h == null then null else (lib.head ((facter h).cpu or [ { } ])).vendor_name or null;
    in
    if v == null then null else vendors.${v} or null;
  facterGpu =
    h:
    if
      facter h != null
      && lib.any (g: lib.hasInfix "NVIDIA" (g.vendor.name or "")) ((facter h).graphics_card or [ ])
    then
      "nvidia"
    else
      null;
in
{
  # a machine is a place (topology/place.nix) with users
  yen.kinds.machine.fields = yen.kinds.place.fields // {
    users = opt (listOf yen.kinds.user) [ ];
    workstation = opt lib.types.bool false; # shared baseline: boot/audio/locale/nix config (macs: nix + darwin defaults)
  };
  # a host's hardware: a facter report decides cpu and gpu when the host file does not say (an explicit value, null too, wins)
  yen.kinds.host.fields = {
    cpu = derive (maybe (enum [
      "amd"
      "intel"
    ])) facterCpu;
    gpu = derive (maybe (enum [ "nvidia" ])) facterGpu;
    wifi = maybe (enum [ "broadcom" ]);
    keyboard = maybe (enum [ "macos" ]); # remapped to mac-style keys
    firmware = maybe (enum [ "all" ]); # non-free firmware too
    form = maybe (enum [
      "laptop"
      "wsl"
      "iso"
    ]);
    desktops = opt (listOf (enum [
      "niri"
      "kde"
      "xfce"
      "gnome"
    ])) [ ];
    layouts = opt (listOf (enum [ "enthium" ])) [ ];
  };
  yen.aspects.hostname = {
    at = yen.helpers.machines;
    os = yen.lib.batteries.nixos.hostname;
  };
}
