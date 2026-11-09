# frodo: vic's laptop. A workstation (bootable), mac keys, laptop; hardware via autoinclude; apps and desktop in session.nix.
{ yen, ... }:
{
  yen.host.frodo = {
    system = yen.system.x86_64-linux;
    stateVersion = "26.11";
    users = [ yen.user.vic ];
    autologin = yen.user.vic; # desktops/autologin.nix
    trusted = true; # holds vic's secrets
    form = "laptop";
    workstation = true; # bootable gives boot, network, locale, bluetooth and pipewire
    keyboard = "macos";
    desktops = [
      "niri"
      "xfce"
    ];
    # vic/pm/notes/impermanence-design.md MIGRATION: enable at step 5, wipeRoot at step 8.
    impermanence = {
      enable = false;
      wipeRoot = false;
    };
  };

}
