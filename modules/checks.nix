# Vix-specific flake check assertions (generic platform-packages check lives in `yen-modules/checks/platforms.nix`).
{ yen, lib, ... }:
let
  vicHome = c: lib.attrByPath [ "home-manager" "users" "vic" ] { home.packages = [ ]; } c.config;
  hasPkg = name: ps: builtins.any (p: lib.getName p == name) ps;
  problems =
    out:
    (nargun: varda: {
      math-works = lib.optional (2 * 11 != 22) "math is broken";
      nargun =
        lib.optional (!hasPkg "ghostty" nargun.home.packages) "ghostty missing"
        ++ lib.optional (!hasPkg "gparted" nargun.home.packages) "gparted missing"
        ++ lib.optional ((nargun.home.sessionVariables.NH_FILE or null) == null) "NH_FILE unset";
      darwin-iterm2 = lib.optional (!hasPkg "iterm2" varda.home.packages) "iterm2 missing";
    })
      (vicHome out.nixosConfigurations.nargun)
      (vicHome out.darwinConfigurations.varda);
in
{
  yen.aspects.vix-config-tests = {
    at = yen.system.x86_64-linux;
    checks =
      { system, out, ... }:
      {
        ${system.name} = lib.mapAttrs (
          name: ps:
          system.legacyPackages.runCommand name { } ''
            ${lib.concatMapStringsSep "\n" (p: "echo ${lib.escapeShellArg p}") ps}
            ${if ps == [ ] then "touch $out" else "exit 1"}
          ''
        ) (problems out);
      };
  };
}
