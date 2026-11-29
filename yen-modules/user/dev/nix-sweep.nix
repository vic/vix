# dev-nix-sweep: opt-in Nix generation and GC root sweeper.
{
  yen.aspects.dev-nix-sweep = {
    homeManager =
      { pkgs, ... }:
      {
        home.packages = [ pkgs.nix-sweep ];
      };
  };
}
