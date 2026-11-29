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
        home.packages = [ pkgs.ghostty ];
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
