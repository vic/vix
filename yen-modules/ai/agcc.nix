# Native Yen kit `ai-agcc`: Anthropic & OpenAI API bridge over a warm `agy acp` (Antigravity) + `claudy`.
{
  yen,
  types,
  inputs,
  ...
}:
let
  agcc = pkgs: (yen.helpers.perSystem pkgs inputs.agcc).packages.default;
  agy = pkgs: "${(yen.helpers.perSystem pkgs inputs.llm-agents).packages.antigravity-cli}/bin/agy";
in
{
  yen.kits.ai-agcc.roles.user = {
    settings.port = types.opt types.port 9899;
    ports =
      { settings, ... }:
      [
        {
          inherit (settings) port;
          what = "agcc";
        }
      ];
    flake-file.inputs.agcc = {
      url = "github:vic/agcc";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    homeLinux =
      { pkgs, settings, ... }:
      {
        home.packages = [
          (agcc pkgs)
          (pkgs.writeShellScriptBin "claudy" ''
            export AGCC_AGY=${agy pkgs}
            exec ${agcc pkgs}/bin/agcc claude "$@"
          '')
        ];
        systemd.user.services.agcc = {
          Unit.Description = "agcc: Anthropic & OpenAI API bridge for Antigravity";
          Service = {
            ExecStart = "${agcc pkgs}/bin/agcc --listen 127.0.0.1:${toString settings.port}";
            Environment = [ "AGCC_AGY=${agy pkgs}" ];
            Restart = "on-failure";
            Nice = 10;
            MemoryMax = "2G";
          };
          Install.WantedBy = [ "default.target" ];
        };
      };
  };
}
