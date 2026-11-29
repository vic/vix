# Vic's user particularity: identity, homeModule export, assemblies composing `./yen-modules/` kits,
# and personal dotfile bindings.
{
  yen,
  at,
  lib,
  ...
}:
{
  yen.user.vic = {
    fullName = "Victor Borja";
    email = "vborja@apache.org";
    shell = "fish";
    admin = true;
    githubUser = "vic";
    gitlabUser = "vic";
    sshSigningKey = "~/.ssh/id_ed25519.pub";
    use = [ yen.aspects.user-headless ];
  };

  yen.export.vic.user = yen.user.vic;

  # Compose reusable developer workspace, dotfiles, and repo-clean kits from `./yen-modules/kits/`
  yen.assemblies.vic-dev = yen.kits.dev-workspace {
    headless.at = yen.aspects.vic-headless;
    full.at = yen.aspects.vic-full;
    gui.at = yen.aspects.vic-gui;
  };

  yen.assemblies.vic-ai = yen.kits.ai-workspace {
    user = {
      at = yen.aspects.vic-headless;
      settings = {
        headroomPort = 8787;
        gebedPort = 7878;
        lightjjPort = 8765;
        lightjjRepoRelPath = "hk/vix";
        yenFleetPath = "/home/vic/hk/vix-clean";
        yenFlakeUri = "path:/home/vic/hk/vix-clean";
      };
    };
  };

  yen.assemblies.vic-dots = yen.kits.dotfiles {
    user = {
      at = yen.aspects.vic-headless;
      settings = {
        dir = ./dots;
        relPath = "modules/vic/dots";
        defaultCheckout = "/home/vic/hk/vix";
      };
    };
  };

  yen.assemblies.vic-repo-clean = yen.kits.repo-clean {
    user = {
      at = yen.aspects.vic-full;
      settings = {
        reposDir = "hk";
        prefix = "hk";
      };
    };
  };

  # Vic's personal dotfile bindings (split by tier so headless homes never pull GUI dots)
  yen.aspects.vic-personal-dots-headless = {
    at = yen.aspects.vic-headless;
    dots = {
      ".config/rtk" = "config/rtk";
      ".config/btop" = "config/btop";
      ".config/bottom" = "config/bottom";
      ".config/gh/config.yml" = "config/gh/config.yml";
      ".config/jjui" = "config/jjui";
    };
    homeManager.home.file.".ssh" = {
      recursive = true;
      source = ./dots/ssh;
    };
  };

  yen.aspects.vic-personal-dots-gui = {
    at = yen.aspects.vic-gui;
    dots = {
      ".config/niri" = "config/niri";
      ".config/noctalia" = "config/noctalia";
      ".config/fontconfig" = "config/fontconfig";
      ".config/autostart/lxqt-config-touchpad-autostart.desktop" =
        "config/autostart/lxqt-config-touchpad-autostart.desktop";
    };
  };

  yen.aspects.vic-personal-dots-full-gui = {
    at = at.all [
      yen.aspects.vic-full
      yen.aspects.vic-gui
    ];
    dots =
      { scope, ... }:
      {
        ".config/wezterm" = "config/wezterm";
        ".config/ghostty" = "config/ghostty";
        ".config/zed" = "config/zed";
        ".config/vscode-vim" = "config/vscode-vim";
        ".config/Code/User/settings.json" = "config/Code/User/settings.json";
        ".config/Code/User/keybindings.json" = "config/Code/User/keybindings.json";
        ".config/Cursor/User/settings.json" = "config/Code/User/settings.json";
        ".config/Cursor/User/keybindings.json" = "config/Code/User/keybindings.json";
      }
      // lib.optionalAttrs (!(yen.helpers.place scope).system.darwin) {
        ".vscode/extensions/extensions.json" = "vscode/extensions/extensions-Linux.json";
        ".cursor/extensions/extensions.json" = "cursor/extensions/extensions-Linux.json";
      };
  };
}
