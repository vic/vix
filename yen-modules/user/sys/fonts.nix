# sys-fonts: opt-in Nerd Fonts on machine user accounts (ignored on walled standalone homes).
{
  yen.aspects.sys-fonts = {
    account =
      { pkgs, ... }:
      {
        packages = [
          pkgs.nerd-fonts.victor-mono
          pkgs.nerd-fonts.jetbrains-mono
          pkgs.nerd-fonts.inconsolata
        ];
      };
  };
}
