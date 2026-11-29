# edit-emacs: opt-in Cycle.js component wiring every declared `yen.emacs.*` distribution
# (packages, wrappers, fish functions, daemon flags, bootstrap activations, and dots).
{
  yen,
  inputs,
  lib,
  ...
}:
let
  dists.instances = yen.kinds.emacs;
  dotsOf =
    ds:
    lib.listToAttrs (
      map (e: lib.nameValuePair ".config/${e.name}" e.configDots) (
        lib.filter (e: e.configDots != null) ds
      )
    );
  homeOf =
    ds:
    { pkgs, ... }:
    let
      emacsPkg = pkgs.emacs;
      install =
        e:
        pkgs.writeShellApplication {
          name = "${e.name}-install";
          runtimeInputs = [
            pkgs.git
            emacsPkg
            pkgs.ripgrep
            pkgs.openssh
          ];
          text = e.bootstrap;
        };
    in
    lib.optionalAttrs (ds != [ ]) {
      programs.emacs.enable = true;
      programs.emacs.package = emacsPkg;
      services.emacs.package = emacsPkg;
      services.emacs.extraOptions = lib.concatMap (e: [
        "--init-directory"
        e.initDir
      ]) (lib.filter (e: e.daemon) ds);
      home.packages =
        lib.concatMap (
          e:
          lib.optional (e.wrapper != null) (
            (yen.helpers.perSystem pkgs inputs.${e.wrapper}).packages.${e.wrapper}.override {
              emacs = emacsPkg;
            }
          )
        ) ds
        ++ lib.concatMap (e: lib.mapAttrsToList pkgs.writeShellScriptBin e.bins) ds;
      programs.fish.functions = lib.mergeAttrsList (
        map (e: lib.mapAttrs (_: body: { inherit body; }) e.fish) ds
      );
      home.activation = lib.listToAttrs (
        map (
          e:
          lib.nameValuePair "${e.name}-install" {
            after = [ "writeBoundary" ];
            before = [ ];
            data = "run ${lib.getExe (install e)}\n";
          }
        ) (lib.filter (e: e.bootstrap != null) ds)
      );
    };
in
{
  yen.aspects.edit-emacs = {
    cycle =
      { tree, ... }:
      {
        tree = [ dists ];
        dots = dotsOf (tree.select dists);
        homeManager = homeOf (tree.select dists);
      };
  };
}
