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
      let
        # Web apps as plain menu entries that open a windowed app via `helium --app=<url>`.
        # The bare command name resolves through PATH, so a helium store-path change cannot
        # break them (the old entries hard-coded store paths and profile app ids).
        webApps = {
          youtube = [
            "YouTube"
            "https://www.youtube.com/"
          ];
          youtube-music = [
            "YouTube Music"
            "https://music.youtube.com/"
          ];
          cinny = [
            "Cinny"
            "https://app.cinny.in/"
          ];
          element = [
            "Element"
            "https://app.element.io/"
          ];
          claude = [
            "Claude"
            "https://claude.ai/"
          ];
          github = [
            "GitHub"
            "https://github.com/"
          ];
          reddit = [
            "Reddit"
            "https://www.reddit.com/"
          ];
          x = [
            "X"
            "https://x.com/"
          ];
          imba = [
            "IMBA"
            "https://pigcassogames.itch.io/imba"
          ];
          ai-studio = [
            "Google AI Studio"
            "https://aistudio.google.com/"
          ];
          ai-forum = [
            "Google AI Developers Forum"
            "https://discuss.ai.google.dev/"
          ];
          antigravity = [
            "Google Antigravity"
            "https://antigravity.google/"
          ];
          berean = [
            "Berean.faith"
            "https://berean.faith/"
          ];
          egw = [
            "EGW Writings"
            "https://egwwritings.org/"
          ];
          lightjj = [
            "lightjj"
            "http://127.0.0.1:8765/"
          ];
          gebed = [
            "Gebed"
            "http://127.0.0.1:7880/"
          ];
        };
      in
      {
        home.packages = lib.filter (lib.meta.availableOn pkgs.stdenv.hostPlatform) [
          pkgs.chromium
          (yen.helpers.perSystem pkgs inputs.helium).packages.default
        ];
        xdg.desktopEntries = lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
          lib.mapAttrs' (id: v: {
            name = "webapp-${id}";
            value = {
              name = builtins.elemAt v 0;
              exec = "helium --app=${builtins.elemAt v 1}";
              categories = [ "Network" ];
            };
          }) webApps
        );
      };
  };
}
