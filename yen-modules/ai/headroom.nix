# Native Yen kit `ai-headroom`: local token-compression proxy + MCP server + ANTHROPIC_BASE_URL.
{
  yen,
  lib,
  ...
}:
let
  headroom = pkgs: pkgs.callPackage ./_pkgs/headroom-ai.nix { };
  argsFor = port: [
    "proxy"
    "--host"
    "127.0.0.1"
    "--port"
    (toString port)
    "--no-telemetry"
  ];
  envFor = settings: {
    HEADROOM_TELEMETRY = "off";
    HEADROOM_MODE = settings.mode;
    HEADROOM_LOSSLESS = if settings.lossless then "1" else "0";
    HEADROOM_LOG_MESSAGES = if settings.logMessages then "1" else "0";
  };
in
{
  yen.kits.ai-headroom.roles.user = {
    settings = {
      port = yen.types.opt yen.types.port 8787;
      mode = yen.types.opt yen.types.str "cache";
      lossless = yen.types.opt yen.types.bool true;
      logMessages = yen.types.opt yen.types.bool true;
    };
    claude-allow = [ "Bash(headroom *)" ];
    ports =
      { settings, ... }:
      [
        {
          inherit (settings) port;
          what = "headroom";
        }
      ];
    ai-mcp =
      { pkgs, ... }:
      {
        headroom = {
          type = "stdio";
          command = lib.getExe (headroom pkgs);
          args = [
            "mcp"
            "serve"
          ];
        };
      };
    homeManager =
      { pkgs, settings, ... }:
      {
        home.packages = [
          (headroom pkgs)
          pkgs.uv
        ];
        programs.claude-code.settings.env = {
          ANTHROPIC_BASE_URL = "http://127.0.0.1:${toString settings.port}";
          HEADROOM_1M = "1";
        };
      };
    homeLinux =
      { pkgs, settings, ... }:
      {
        systemd.user.services.headroom = {
          Unit = {
            Description = "Headroom token-compression proxy for AI coding agents";
            After = [ "network-online.target" ];
            Wants = [ "network-online.target" ];
          };
          Service = {
            Environment = lib.mapAttrsToList (k: v: "${k}=${v}") (envFor settings);
            ExecStart = lib.escapeShellArgs ([ (lib.getExe (headroom pkgs)) ] ++ argsFor settings.port);
            Restart = "on-failure";
            RestartSec = 5;
            TimeoutStartSec = "infinity";
          };
          Install.WantedBy = [ "default.target" ];
        };
      };
    homeDarwin =
      { pkgs, settings, ... }:
      {
        launchd.agents.headroom = {
          enable = true;
          config = {
            ProgramArguments = [ (lib.getExe (headroom pkgs)) ] ++ argsFor settings.port;
            EnvironmentVariables = envFor settings;
            KeepAlive = {
              Crashed = true;
              SuccessfulExit = false;
            };
            ProcessType = "Background";
            RunAtLoad = true;
            ThrottleInterval = 5;
          };
        };
      };
  };
}
