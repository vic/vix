# Native Yen kit `sops-secrets`:
# - `fleet` role: checks every file in `secretsDir` is owned by a declared `yen.secret.<name>`
# - `user` role: wires `sops-nix` Home Manager module from the user's `secrets` sink
{
  yen,
  lib,
  inputs,
  ...
}:
let
  b = builtins;
  covered = ss: map (s: baseNameOf s.sopsFile) (lib.filter (s: s.sopsFile != null) ss);
in
{
  yen.kits.sops-secrets.roles = {
    fleet = {
      settings = {
        secretsDir = yen.types.maybe yen.types.path;
        relPath = yen.types.opt yen.types.str "secrets";
      };
      errors =
        { sops, settings, ... }:
        if settings.secretsDir == null then
          [ ]
        else
          map (f: "secret: ${settings.relPath}/${f} is no yen.secret") (
            lib.subtractLists (covered (lib.attrValues sops)) (b.attrNames (b.readDir settings.secretsDir))
          );
    };

    user = {
      settings = {
        defaultSopsFile = yen.types.maybe yen.types.path;
        ageSshKeyPaths = yen.types.opt (yen.types.listOf yen.types.str) [ ];
        validateSopsFiles = yen.types.opt yen.types.bool false;
      };
      flake-file.inputs.sops-nix = {
        url = "github:Mic92/sops-nix";
        inputs.nixpkgs.follows = "nixpkgs";
      };
      homeManager =
        {
          config,
          secrets,
          sops,
          settings,
          ...
        }:
        lib.optionalAttrs (secrets != [ ] && settings.defaultSopsFile != null) {
          imports = [ inputs.sops-nix.homeManagerModules.sops ];
          sops = {
            inherit (settings) defaultSopsFile validateSopsFiles;
            age.sshKeyPaths =
              if settings.ageSshKeyPaths != [ ] then
                settings.ageSshKeyPaths
              else
                [ "${config.home.homeDirectory}/.ssh/id_ed25519" ];
            secrets = yen.helpers.sopsSecrets sops secrets;
          };
        };
    };
  };
}
