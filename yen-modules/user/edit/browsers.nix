# edit-browsers: opt-in cross-platform browsers (chromium on Linux, helium everywhere) + nixos search fish helpers.
{
  yen,
  inputs,
  ...
}:
{
  yen.aspects.edit-browsers = {
    flake-file.inputs = {
      helium = {
        url = "github:vikingnope/helium-browser-nix-flake";
        inputs = {
          nixpkgs.follows = "nixpkgs";
          utils.follows = "flake-utils";
        };
      };
      nixpkgs-darwin.follows = "nixpkgs";
      flake-utils.url = "github:numtide/flake-utils";
    };
    fish-functions = {
      nixos-opt.description = "Open a browser on search.nixos.org for options";
      nixos-opt.body = ''open "https://search.nixos.org/options?sort=relevance&query=$argv"'';
      nixos-pkg.description = "Open a browser on search.nixos.org for packages";
      nixos-pkg.body = ''open "https://search.nixos.org/packages?sort=relevance&query=$argv"'';
      repology-nixpkgs.description = "Open a browser on search for nixpkgs on repology.org";
      repology-nixpkgs.body = ''open "https://repology.org/projects/?inrepo=nix_unstable&search=$argv"'';
    };
    homeManager =
      { lib, pkgs, ... }:
      {
        home.packages = lib.filter (lib.meta.availableOn pkgs.stdenv.hostPlatform) [
          pkgs.chromium
          (yen.helpers.perSystem pkgs inputs.helium).packages.default
        ];
      };
  };
}
