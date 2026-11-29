# edit-nvim & edit-nvim-gui: opt-in installation of all declared `yen.vim.*` profiles and neovide GUI wrappers.
{ yen, ... }:
let
  profiles = builtins.attrNames yen.vim;
  inherit (yen.helpers) own;
in
{
  yen.aspects.edit-nvim = {
    homeManager =
      { out, pkgs, ... }:
      {
        home.packages = map (p: (own out pkgs).${p}) profiles ++ [ pkgs.neovim-remote ];
        home.sessionVariables.EDITOR = "vim";
      };
  };

  yen.aspects.edit-nvim-gui = {
    homeManager =
      { out, pkgs, ... }:
      {
        home.packages =
          map (p: (own out pkgs)."${p}-gui") (builtins.filter (p: own out pkgs ? "${p}-gui") profiles)
          ++ [ pkgs.neovide ];
        home.sessionVariables.VISUAL = "vim-gui";
      };
  };
}
