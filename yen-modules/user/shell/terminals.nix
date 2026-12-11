# shell-terminals: opt-in cross-platform terminal emulators (wezterm, Linux ghostty, Darwin iterm2 + ghostty-bin).
{
  yen.aspects.shell-terminals = {
    homeManager =
      { pkgs, ... }:
      {
        home.packages = [ pkgs.wezterm ];
      };
    homeLinux =
      { pkgs, ... }:
      {
        home.packages = [ pkgs.ghostty pkgs.alacritty pkgs.rio ];
        # force: replaces the stock comment-only config.toml rio wrote itself
        xdg.configFile."rio/config.toml" = {
          force = true;
          text = ''
            [window]
            decorations = "Disabled"

            # vim-like: alt = leader, hjkl move, vi mode (alt+space) has native vim motions
            [bindings]
            keys = [
              { key = "h", with = "alt", action = "SelectPrevTab" },
              { key = "l", with = "alt", action = "SelectNextTab" },
              { key = "j", with = "alt", action = "SelectNextSplit" },
              { key = "k", with = "alt", action = "SelectPrevSplit" },
              { key = "h", with = "alt | shift", action = "MoveCurrentTabToPrev" },
              { key = "l", with = "alt | shift", action = "MoveCurrentTabToNext" },
              { key = "v", with = "alt", action = "SplitRight" },
              { key = "s", with = "alt", action = "SplitDown" },
              { key = "t", with = "alt", action = "CreateTab" },
              { key = "x", with = "alt", action = "CloseSplitOrTab" },
              { key = "u", with = "alt", action = "ScrollHalfPageUp" },
              { key = "d", with = "alt", action = "ScrollHalfPageDown" },
              { key = "g", with = "alt", action = "ScrollToTop" },
              { key = "g", with = "alt | shift", action = "ScrollToBottom" },
              { key = "/", with = "alt", action = "SearchForward" },
              { key = "?", with = "alt | shift", action = "SearchBackward" },
              { key = "y", with = "alt", action = "Copy" },
              { key = "p", with = "alt", action = "Paste" },
              { key = "1", with = "super", action = "SelectTab(0)" },
              { key = "2", with = "super", action = "SelectTab(1)" },
              { key = "3", with = "super", action = "SelectTab(2)" },
              { key = "4", with = "super", action = "SelectTab(3)" },
              { key = "5", with = "super", action = "SelectTab(4)" },
              { key = "6", with = "super", action = "SelectTab(5)" },
              { key = "7", with = "super", action = "SelectTab(6)" },
              { key = "8", with = "super", action = "SelectTab(7)" },
              { key = "9", with = "super", action = "SelectLastTab" },
              { key = "space", with = "alt", action = "ToggleVIMode" },
              { key = "esc", mode = "vi", action = "ToggleVIMode" },
            ]
          '';
        };
      };
    homeDarwin =
      { pkgs, ... }:
      {
        home.packages = [
          pkgs.iterm2
          pkgs.ghostty-bin
        ];
      };
  };
}
