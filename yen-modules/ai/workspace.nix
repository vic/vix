# Composite Yen kit `ai-workspace` using native `parts`:
# Wires Claude Code, Antigravity/Gemini CLI, Headroom proxy, Gebed, Lightjj, Yen MCP,
# and standard code-discovery MCPs/skills/plugins — all sharing the same unified AI sinks!
# Compose the whole bundle in one assembly, drop any sub-aspect via `drop = [ ... ]`,
# or compose individual kits (`ai-claude`, `ai-antigravity`, `ai-headroom`, ...) directly.
{
  yen,
  types,
  ...
}:
{
  yen.kits.ai-workspace = {
    roles.user = {
      settings = {
        headroomPort = types.opt types.port 8787;
        gebedPort = types.opt types.port 7878;
        lightjjPort = types.opt types.port 8765;
        lightjjRepoRelPath = types.maybe types.str;
        yenFleetPath = types.maybe types.str;
        yenFlakeUri = types.maybe types.str;
      };
    };

    parts =
      { roles, ... }:
      {
        claude = yen.kits.ai-claude {
          user.at = roles.user.at;
        };
        antigravity = yen.kits.ai-antigravity {
          user.at = roles.user.at;
        };
        headroom = yen.kits.ai-headroom {
          user = {
            at = roles.user.at;
            settings.port = roles.user.settings.headroomPort;
          };
        };
        gebed = yen.kits.ai-gebed {
          user = {
            at = roles.user.at;
            settings.port = roles.user.settings.gebedPort;
          };
        };
        lightjj = yen.kits.ai-lightjj {
          user = {
            at = roles.user.at;
            settings = {
              port = roles.user.settings.lightjjPort;
              repoRelPath = roles.user.settings.lightjjRepoRelPath;
            };
          };
        };
        yen-mcp = yen.kits.ai-mcp-yen {
          user = {
            at = roles.user.at;
            settings = {
              fleetPath = roles.user.settings.yenFleetPath;
              flakeUri = roles.user.settings.yenFlakeUri;
            };
          };
        };
      };
  };

  yen.aspects.ai-workspace-capabilities = {
    at = yen.kits.ai-workspace.roles.user;
    use = [
      yen.aspects.ai-claude-allow
      yen.aspects.ai-claude-scripts
      yen.aspects.ai-claude-session-tools
      yen.aspects.ai-mcp-codebase-memory
      yen.aspects.ai-mcp-quipu
      yen.aspects.ai-mcp-codegraph
      yen.aspects.ai-tools-rtk
      yen.aspects.ai-tools-beads
      yen.aspects.ai-plugins-standard
      yen.aspects.ai-skills-core
      yen.aspects.ai-skills-gstack
      yen.aspects.ai-skills-egm
      yen.aspects.ai-skills-yen
      yen.aspects.ai-ircc
      yen.aspects.ai-tuios
    ];
  };
}
