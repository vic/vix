# Native Yen kit `ai-lightjj`: Jujutsu browser UI + skill + systemd user service.
{
  yen,
  inputs,
  ...
}:
let
  lightjj = pkgs: (yen.helpers.perSystem pkgs inputs.lightjj).packages.default;
in
{
  yen.kits.ai-lightjj.roles.user = {
    settings = {
      port = yen.types.opt yen.types.port 8765;
      repoRelPath = yen.types.maybe yen.types.str;
    };
    ports =
      { settings, ... }:
      [
        {
          inherit (settings) port;
          what = "lightjj";
        }
      ];
    flake-file.inputs.lightjj = {
      url = "github:chronologos/lightjj";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ai-skills.lightjj = "${inputs.lightjj}/cmd/lightjj/SKILL.md";
    homeManager =
      { pkgs, ... }:
      {
        home.packages = [ (lightjj pkgs) ];
      };
    homeLinux =
      {
        pkgs,
        config,
        settings,
        ...
      }:
      (repoFlag: {
        systemd.user.services.lightjj = {
          Unit.Description = "lightjj multi-repo jj UI";
          Service = {
            ExecStart = "${lightjj pkgs}/bin/lightjj${repoFlag} --addr 127.0.0.1:${toString settings.port} --no-browser";
            Restart = "on-failure";
            Nice = 10;
            MemoryMax = "512M";
          };
          Install.WantedBy = [ "default.target" ];
        };
      })
        (
          if settings.repoRelPath != null then
            " -R ${config.home.homeDirectory}/${settings.repoRelPath}"
          else
            ""
        );
  };
}
