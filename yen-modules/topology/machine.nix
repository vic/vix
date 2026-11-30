# Machines & ref-typed hardware enums (zero strings!):
# Inheritance hierarchy: place -> machine -> { mac, linux -> { host, guest } }.
{
  yen,
  lib,
  ...
}:
let
  b = builtins;
  facterOf =
    h:
    if h.facterFile != null && b.pathExists h.facterFile then
      (b.fromJSON (b.readFile h.facterFile)).hardware
    else
      null;

  vendors = {
    AuthenticAMD = yen.cpu.amd;
    GenuineIntel = yen.cpu.intel;
  };

  facterCpu =
    h:
    (
      hw:
      if hw == null then
        null
      else
        (v: if v == null then null else vendors.${v} or null) (
          (lib.head (hw.cpu or [ { } ])).vendor_name or null
        )
    )
      (facterOf h);

  facterGpu =
    h:
    (
      hw:
      if
        hw != null && lib.any (g: lib.hasInfix "NVIDIA" (g.vendor.name or "")) (hw.graphics_card or [ ])
      then
        yen.gpu.nvidia
      else
        null
    )
      (facterOf h);
in
{
  # ── Ref-typed hardware, form, desktop, and layout data kinds (zero string enums!) ──
  yen.kinds.cpu = { };
  yen.cpu.amd = { };
  yen.cpu.intel = { };

  yen.kinds.gpu = { };
  yen.gpu.nvidia = { };

  yen.kinds.wifi = { };
  yen.wifi.broadcom = { };

  yen.kinds.keyboard = { };
  yen.keyboard.macos = { };

  yen.kinds.firmware = { };
  yen.firmware.all = { };

  yen.kinds.form = { };
  yen.form.laptop = { };
  yen.form.wsl = { };
  yen.form.iso = { };

  yen.kinds.desktop = { };
  yen.desktop.niri = { };
  yen.desktop.kde = { };
  yen.desktop.xfce = { };
  yen.desktop.gnome = { };

  yen.kinds.layout = { };
  yen.layout.enthium = { };

  # ── Kind inheritance via `extends` ──
  yen.kinds.machine = {
    extends = yen.kinds.place;
    fields = {
      users = yen.types.opt (yen.types.listOf yen.kinds.user) [ ];
      workstation = yen.types.opt yen.types.bool false;
      sharedPkgs = yen.types.opt yen.types.bool false;
      impermanence = {
        enable = yen.types.opt yen.types.bool false;
        wipeRoot = yen.types.opt yen.types.bool false;
      };
    };
  };

  yen.kinds.linux = {
    extends = yen.kinds.machine;
  };

  yen.kinds.host = {
    extends = yen.kinds.linux;
    fields = {
      facterFile = yen.types.maybe yen.types.path;
      cpu = yen.types.derive (yen.types.maybe yen.kinds.cpu) facterCpu;
      gpu = yen.types.derive (yen.types.maybe yen.kinds.gpu) facterGpu;
      wifi = yen.types.maybe yen.kinds.wifi;
      keyboard = yen.types.maybe yen.kinds.keyboard;
      firmware = yen.types.maybe yen.kinds.firmware;
      form = yen.types.maybe yen.kinds.form;
      desktops = yen.types.opt (yen.types.listOf yen.kinds.desktop) [ ];
      layouts = yen.types.opt (yen.types.listOf yen.kinds.layout) [ ];
      locale = yen.types.opt yen.types.str "en_US.UTF-8";
      timeZone = yen.types.opt yen.types.str "UTC";
      xkbLayout = yen.types.opt yen.types.str "us";
      xkbVariant = yen.types.opt yen.types.str "";
    };
  };

  yen.kinds.guest.extends = yen.kinds.linux;
  yen.kinds.mac.extends = yen.kinds.machine;

  yen.aspects.hostname = {
    at = yen.kinds.machine;
    os = { machine, ... }: { networking.hostName = machine.name; };
  };
}
