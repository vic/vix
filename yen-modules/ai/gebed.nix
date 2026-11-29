# Native Yen kit `ai-gebed`: beads browser UI + MCP server + skill + systemd user service.
{
  yen,
  types,
  inputs,
  lib,
  ...
}:
let
  gebed = pkgs: (yen.helpers.perSystem pkgs inputs.gebed).packages.default;
in
{
  yen.kits.ai-gebed.roles.user = {
    settings.port = types.opt types.port 7878;
    ports =
      { settings, ... }:
      [
        {
          inherit (settings) port;
          what = "gebed";
        }
      ];
    flake-file.inputs.gebed = {
      url = "github:vic/gebed";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ai-skills.gebed-pm = "${inputs.gebed}/internal/skill/gebed-pm";
    ai-mcp =
      { pkgs, ... }:
      {
        gebed = {
          type = "stdio";
          command = lib.getExe (gebed pkgs);
          args = [ "mcp" ];
        };
      };
    homeManager =
      { pkgs, ... }:
      {
        home.packages = [ (gebed pkgs) ];
      };
    homeLinux =
      { pkgs, settings, ... }:
      let
        llm = (yen.helpers.perSystem pkgs inputs.llm-agents).packages;
      in
      {
        systemd.user.services.gebed = {
          Unit.Description = "gebed beads UI";
          Service = {
            ExecStart = "${gebed pkgs}/bin/gebed --addr 127.0.0.1:${toString settings.port}";
            Environment = [ "PATH=${lib.makeBinPath [ llm.beads-rust ]}" ];
            Restart = "on-failure";
            Nice = 10;
            MemoryMax = "512M";
          };
          Install.WantedBy = [ "default.target" ];
        };
      };
  };
}
