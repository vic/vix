# Vic's personal fish aliases, abbreviations, functions, and direnv go helper.
{ yen, inputs, ... }:
{
  yen.aspects.vic-fish = {
    at = yen.aspects.vic-headless;
    fish-functions = import ./shell/_fish/functions.nix { };
    homeManager = {
      programs.fish = {
        shellAliases = import ./shell/_fish/aliases.nix;
        shellAbbrs = import ./shell/_fish/abbrs.nix;
      };
      home.file.".config/direnv/lib/use_vix_go.sh".text = ''
        use_vix_go() {
          use nix_installables ${inputs.nixpkgs}#go ${inputs.nixpkgs}#gopls
        }
      '';
    };
  };
}
