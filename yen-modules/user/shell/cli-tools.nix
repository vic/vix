# shell-cli-tools: opt-in everyday CLI packages, nh, and zoxide.
{
  yen.aspects.shell-cli-tools = {
    homeManager =
      { pkgs, ... }:
      {
        programs.nh.enable = true;
        programs.zoxide = {
          enable = true;
          enableFishIntegration = true;
          options = [ "--cmd cd" ];
        };
        home.packages = [
          pkgs.bat
          pkgs.bottom
          pkgs.duf
          pkgs.dust
          pkgs.eza
          pkgs.fd
          pkgs.fzf
          pkgs.glow
          pkgs.helix
          pkgs.htop
          pkgs.ispell
          pkgs.multimarkdown
          pkgs.ouch
          pkgs.procs
          pkgs.ripgrep
          pkgs.sd
          pkgs.tealdeer
          pkgs.television
          pkgs.tokei
          pkgs.xh
          pkgs.yazi
          pkgs.zellij
        ];
      };
  };
}
