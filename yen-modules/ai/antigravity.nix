# Native Yen kit `ai-antigravity`: renders the EXACT SAME harness-agnostic AI sinks
# (`ai-mcp`, `ai-skills`, `ai-agents`, `ai-rules`, `ai-context`, `ai-memory`) into Antigravity & Gemini CLI.
# Completely decoupled from `programs.claude-code` — works standalone or alongside Claude Code!
{
  yen,
  inputs,
  lib,
  ...
}:
let
  b = builtins;
  inherit (yen.helpers) evalAiMcp;

  # Normalize Claude-style subagent frontmatter for Antigravity / Gemini CLI
  toAgyAgent =
    pkgs: agent:
    (
      text:
      (
        filtered:
        pkgs.writeText "antigravity-agent" (
          lib.concatStringsSep "\n" (
            map (
              line:
              if lib.hasPrefix "tools: " line && !lib.hasPrefix "tools: [" line then
                "tools: [" + (lib.removePrefix "tools: " line) + "]"
              else if lib.hasPrefix "skills: " line && !lib.hasPrefix "skills: [" line then
                "skills: [" + (lib.removePrefix "skills: " line) + "]"
              else
                line
            ) filtered
          )
        )
      )
        (
          b.filter (line: !lib.hasPrefix "model: " line && !lib.hasPrefix "effort: " line) (
            lib.splitString "\n" text
          )
        )
    )
      (if lib.isDerivation agent || lib.isPath agent then b.readFile "${agent}" else agent);
in
{
  # The hub is a gui app: only graphical users get it (the no-gui check holds headless homes to this).
  # Antigravity comes only from llm-agents; the nixpkgs IDE (programs.antigravity) is older, so it is not installed.
  yen.aspects.ai-antigravity-gui = {
    at = yen.aspects.user.gui;
    homeManager =
      { pkgs, ... }:
      {
        home.packages = [ (yen.helpers.perSystem pkgs inputs.llm-agents).packages.antigravity-hub ];
      };
  };

  yen.kits.ai-antigravity.roles.user = {
    unfree = [
      "antigravity-cli"
      "antigravity-hub"
    ];
    homeManager =
      {
        config,
        pkgs,
        ai-mcp ? [ ],
        ai-skills ? { },
        ai-agents ? { },
        ai-rules ? { },
        ai-context ? null,
        ai-memory ? { },
        ...
      }:
      let
        llm = (yen.helpers.perSystem pkgs inputs.llm-agents).packages;
        mcpServers = evalAiMcp { inherit pkgs config lib; } ai-mcp;
        agentFiles = lib.mapAttrs' (
          name: agent:
          lib.nameValuePair ".gemini/antigravity-cli/agents/${name}.md" {
            source = toAgyAgent pkgs agent;
          }
        ) ai-agents;
        ruleFiles = lib.mapAttrs' (
          name: ruleText:
          lib.nameValuePair ".gemini/config/rules/${name}.md" {
            text = ruleText;
          }
        ) ai-rules;
        configSkillFiles = lib.mapAttrs' (
          name: src: lib.nameValuePair ".gemini/config/skills/${name}" { source = src; }
        ) ai-skills;
        memoryFiles = lib.mapAttrs' (
          name: src: lib.nameValuePair ".gemini/${name}" { source = src; }
        ) ai-memory;
      in
      {
        home.packages = [ llm.antigravity-cli ];

        programs.antigravity-cli = {
          enable = true;
          package = llm.antigravity-cli;
          inherit mcpServers;
          skills = ai-skills;
          context = lib.optionalAttrs (ai-context != null) {
            GEMINI = ai-context;
            AGENTS = ai-context;
          };
        };

        home.file =
          agentFiles
          // ruleFiles
          // configSkillFiles
          // memoryFiles
          // {
            ".gemini/skills".source =
              config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.gemini/antigravity-cli/skills";
            ".gemini/agents".source =
              config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.gemini/antigravity-cli/agents";
            ".gemini/settings.json".source = (pkgs.formats.json { }).generate "gemini-cli-settings.json" {
              mcpServers = config.programs.antigravity-cli.mcpServers;
            };
          };
      };
  };
}
