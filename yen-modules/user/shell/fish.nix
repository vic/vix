# shell-fish: opt-in fish shell consuming `fish-functions` sink, with television, fzf, and nix-your-shell.
{ inputs, ... }:
{
  yen.aspects.shell-fish = {
    flake-file.inputs.tv-fish-complete = {
      url = "github:vic/tv-fish-complete";
      flake = false;
    };
    homeManager =
      { pkgs, fish-functions, ... }:
      {
        home.file.".config/fish/conf.d/tv.fish".text = ''
          ${pkgs.television}/bin/tv init fish | source
        '';
        home.file.".config/fish/conf.d/tv-complete.fish".source =
          "${inputs.tv-fish-complete}/tv-complete.fish";
        programs.fzf = {
          enable = true;
          # fzf's fish bindings take ctrl-r from tv's fish-history widget.
          enableFishIntegration = false;
        };
        programs.nix-your-shell.enable = true;
        programs.fish = {
          enable = true;
          functions = fish-functions;
          plugins = [ ];
        };
      };
  };
}
