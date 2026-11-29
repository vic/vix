# dev-nix: opt-in Nix tooling packages.
{
  yen.aspects.dev-nix = {
    flake-file.inputs.trix = {
      url = "github:aanderse/trix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    homeManager =
      { pkgs, ... }:
      {
        home.packages = [
          pkgs.cachix
          pkgs.nix-eval-jobs
          pkgs.nix-search-cli
          pkgs.nixd
          pkgs.nixfmt
          pkgs.statix
        ];
      };
  };
}
