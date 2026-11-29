# platforms check: pure-eval check that every package on every host, mac, and embedded HM user is available on its platform.
{
  yen,
  lib,
  ...
}:
let
  allUserPkgs =
    c: lib.concatMap (u: u.home.packages or [ ]) (lib.attrValues (c.config.home-manager.users or { }));

  mismatch =
    platform: ps:
    map (p: "${lib.getName p} not available on ${platform.system}") (
      builtins.filter (p: !lib.meta.availableOn platform p) ps
    );

  platforms =
    instances: configs:
    lib.mapAttrs' (
      host: _:
      (
        c:
        lib.nameValuePair "platform-packages-${host}" (
          mismatch c.pkgs.stdenv.hostPlatform (c.config.environment.systemPackages ++ allUserPkgs c)
        )
      )
        configs.${host}
    ) instances;
in
{
  yen.aspects.platform-package-checks = {
    at = yen.system.x86_64-linux;
    checks =
      { system, out, ... }:
      {
        ${system.name} =
          lib.mapAttrs
            (
              name: ps:
              system.legacyPackages.runCommand name { } ''
                ${lib.concatMapStringsSep "\n" (p: "echo ${lib.escapeShellArg p}") ps}
                ${if ps == [ ] then "touch $out" else "exit 1"}
              ''
            )
            (
              platforms yen.host (out.nixosConfigurations or { })
              // platforms yen.mac (out.darwinConfigurations or { })
            );
      };
  };
}
