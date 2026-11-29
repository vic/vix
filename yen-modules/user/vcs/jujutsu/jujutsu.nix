# vcs-jj: opt-in wrapped Jujutsu + jjui + majjit using user identity and `user.sshSigningKey`.
{ yen, inputs, ... }:
let
  wrapped =
    pkgs: name: tui:
    pkgs.writeShellApplication {
      inherit name;
      text = ''
        ssh-add -l || ssh-add
        ${pkgs.lib.getExe tui} "$@"
      '';
    };
in
{
  yen.aspects.vcs-jj = {
    use = [
      yen.aspects.vcs-jj-aliases
      yen.aspects.vcs-jj-revsets
      yen.aspects.vcs-jj-ui
    ];
    flake-file.inputs = {
      jjui = {
        url = "github:idursun/jjui";
        inputs.flake-parts.follows = "flake-parts";
        inputs.nixpkgs.follows = "nixpkgs";
      };
      majjit = {
        url = "github:anthrofract/majjit";
        inputs.nixpkgs.follows = "nixpkgs";
      };
      gojo = {
        url = "github:hackrdotsh/gojo";
        inputs.nixpkgs.follows = "nixpkgs";
      };
      flake-parts = {
        url = "github:hercules-ci/flake-parts";
        inputs.nixpkgs-lib.follows = "nixpkgs-lib";
      };
      nixpkgs-lib.follows = "nixpkgs";
      nix-wrapper-modules = {
        url = "github:nix-community/nix-wrapper-modules";
        inputs.nixpkgs.follows = "nixpkgs";
      };
    };
    homeManager =
      {
        config,
        pkgs,
        user,
        ...
      }:
      let
        jjui = (yen.helpers.perSystem pkgs inputs.jjui).packages.jjui;
        majjit = (yen.helpers.perSystem pkgs inputs.majjit).packages.majjit;
      in
      {
        home.packages = [
          (wrapped pkgs "jjui" jjui)
          (wrapped pkgs "majjit" majjit)
          (inputs.nix-wrapper-modules.wrappers.jujutsu.wrap {
            inherit pkgs;
            settings = config.programs.jujutsu.settings;
          })
        ];
        programs.jujutsu.settings = {
          user.name = user.fullName;
          user.email = user.email;
          revsets.log = "default()";
          signing = {
            behaviour = "own";
            backend = "ssh";
            key = user.sshSigningKey;
          };
        };
      };
  };
}
