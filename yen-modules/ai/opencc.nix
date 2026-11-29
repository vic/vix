# Native Yen kit `ai-opencc`: OpenAI-compatible API talking to local Claude Code sessions.
{
  yen,
  types,
  inputs,
  ...
}:
let
  opencc = pkgs: (yen.helpers.perSystem pkgs inputs.opencc).packages.default;
in
{
  yen.kits.ai-opencc.roles.user = {
    settings.port = types.opt types.port 9898;
    ports =
      { settings, ... }:
      [
        {
          inherit (settings) port;
          what = "opencc";
        }
      ];
    flake-file.inputs.opencc = {
      url = "github:vic/opencc";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    homeLinux =
      { pkgs, settings, ... }:
      {
        home.packages = [ (opencc pkgs) ];
        systemd.user.services.opencc = {
          Unit.Description = "opencc: OpenAI API for Claude Code sessions";
          Service = {
            ExecStart = "${opencc pkgs}/bin/opencc --listen 127.0.0.1:${toString settings.port}";
            Restart = "on-failure";
            Nice = 10;
            MemoryMax = "256M";
          };
          Install.WantedBy = [ "default.target" ];
        };
      };
  };
}
