# shell-direnv: opt-in nix-direnv + use_nix_installables helper; machines with users keep devshell closures alive.
{
  yen,
  at,
  ...
}:
let
  use_nix_installables = ''
    use_nix_installables() {
      direnv_load nix shell "''${@}" -c $direnv dump
    }
  '';
in
{
  yen.aspects.shell-direnv = {
    homeManager = {
      programs.direnv.enable = true;
      programs.direnv.nix-direnv.enable = true;
      home.file.".config/direnv/lib/use_nix_installables.sh".text = use_nix_installables;
    };
  };

  # Keep devshell closures alive across GC on every machine with users
  yen.aspects.direnv-host = {
    at = at.all [
      yen.kinds.machine
      (at.has yen.kinds.user)
    ];
    os = {
      nix.settings.keep-outputs = true;
      nix.settings.keep-derivations = true;
    };
  };
}
