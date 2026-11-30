# Native Yen kit `ai-claude`: renders unified AI sinks (`ai-mcp`, `ai-skills`, `ai-agents`,
# `ai-rules`, `ai-context`, `ai-memory`, `ai-marketplaces`, `ai-plugins`, `claude`, `claude-allow`)
# into `programs.claude-code` + store-pinned `known_marketplaces.json`, plus reusable base aspects.
{
  yen,
  inputs,
  lib,
  ...
}:
let
  b = builtins;
  inherit (yen.helpers) evalAiMcp;
in
{
  yen.kits.ai-claude.roles.user = {
    settings = {
      theme = yen.types.opt yen.types.str "auto";
      verbose = yen.types.opt yen.types.bool true;
      effortLevel = yen.types.opt yen.types.str "xhigh";
      autoMemoryDirectory = yen.types.opt yen.types.str "~/.claude/memory";
      enableNixLsp = yen.types.opt yen.types.bool true;
    };
    unfree = [
      "copilot-language-server"
      "claude"
      "github-copilot-cli"
    ];
    git-ignores = [ ".claude" ];
    claude =
      { claude-allow, settings, ... }:
      {
        rank = 0;
        set = {
          inherit (settings)
            theme
            verbose
            effortLevel
            autoMemoryDirectory
            ;
          remoteControlAtStartup = false;
          includeCoAuthoredBy = false;
          gitAttribution = false;
          attribution = {
            commit = "";
            pr = "";
          };
          teammateMode = "in-process";
          permissions.allow = claude-allow;
          env = {
            CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS = "1";
            ENABLE_TOOL_SEARCH = "auto:5";
            DISABLE_AUTO_COMPACT = "1";
          };
        };
      };
    homeManager =
      {
        pkgs,
        config,
        settings,
        claude ? { },
        ai-mcp ? [ ],
        ai-skills ? { },
        ai-agents ? { },
        ai-rules ? { },
        ai-context ? null,
        ai-memory ? { },
        ai-marketplaces ? { },
        ai-plugins ? { },
        ...
      }:
      {
        home.packages = [
          pkgs.nodejs_22
          pkgs.jq
        ]
        ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
          pkgs.socat
          pkgs.bubblewrap
        ];

        programs.claude-code = {
          enable = true;
          package = (yen.helpers.perSystem pkgs inputs.llm-agents).packages.claude-code;
          enableMcpIntegration = true;
          mcpServers = evalAiMcp { inherit pkgs config lib; } ai-mcp;
          skills = ai-skills;
          agents = ai-agents;
          rules = ai-rules;
          settings = claude // lib.optionalAttrs (ai-plugins != { }) { enabledPlugins = ai-plugins; };
        }
        // lib.optionalAttrs (ai-context != null) { context = ai-context; }
        // lib.optionalAttrs settings.enableNixLsp {
          lspServers.nix = {
            command = lib.getExe pkgs.nil;
            extensionToLanguage.".nix" = "nix";
          };
        };

        home.file =
          lib.mapAttrs' (name: src: lib.nameValuePair ".claude/${name}" { source = src; }) ai-memory
          // lib.optionalAttrs (ai-marketplaces != { }) {
            ".claude/plugins/known_marketplaces.json".source =
              (pkgs.formats.json { }).generate "claude-code-known-marketplaces.json"
                (
                  lib.mapAttrs (name: url: {
                    source =
                      if name == "claude-plugins-official" then
                        {
                          source = "github";
                          repo = lib.removePrefix "github:" url;
                        }
                      else
                        {
                          source = "directory";
                          path = "${inputs.${name}}";
                        };
                    installLocation = "${inputs.${name}}";
                    lastUpdated = "1970-01-01T00:00:00Z";
                    autoUpdate = false;
                  }) ai-marketplaces
                );
          };
      };
  };

  # Opt-in base read-only / git / nix Claude permission allowlist
  yen.aspects.ai-claude-allow = {
    claude-allow = [
      "Read(**)"
      "Edit(**)"
      "Grep(**)"
      "LS(**)"
      "WebSearch"
      "TodoRead(**)"
      "TodoWrite(**)"
      "Task(**)"

      "Bash(git status *)"
      "Bash(git diff *)"
      "Bash(git log *)"
      "Bash(git show *)"
      "Bash(git blame *)"
      "Bash(git rev-parse *)"
      "Bash(git remote *)"
      "Bash(git branch:*)"
      "Bash(git push origin main)"
      "Bash(git fetch *)"
      "Bash(git add *)"
      "Bash(git commit *)"
      "Bash(git stash *)"

      "Bash(treefmt *)"
      "Bash(just *)"

      "Bash(nix eval *)"
      "Bash(nix flake *)"
      "Bash(nix build *)"
      "Bash(nix fmt)"
      "Bash(nix develop *)"

      "Bash(ls:*)"
      "Bash(cat:*)"
      "Bash(head:*)"
      "Bash(tail:*)"
      "Bash(grep:*)"
      "Bash(rg:*)"
      "Bash(fd:*)"
      "Bash(find:*)"
      "Bash(which:*)"
      "Bash(pwd)"
      "Bash(whoami)"
      "Bash(uname:*)"
      "Bash(wc *)"
      "Bash(rg *)"
      "Bash(jq *)"
      "Bash(yq *)"
      "Bash(sort *)"
      "Bash(journalctl *)"
    ];
  };

  # Opt-in Claude Code hook scripts (direnv snapshot, budget gate, subagent-stop)
  yen.aspects.ai-claude-scripts = {
    homeManager =
      { config, ... }:
      let
        hook = script: {
          type = "command";
          command = "bash ${config.home.homeDirectory}/.claude/${script} || true";
        };
        on = script: [ { hooks = [ (hook script) ]; } ];
      in
      {
        programs.claude-code.settings = {
          env.CLAUDE_ENV_FILE = "${config.home.homeDirectory}/.claude/direnv-snapshot.sh";
          hooks = {
            SessionStart = on "load-direnv.sh" ++ on "budget.sh SessionStart";
            CwdChanged = on "load-direnv.sh";
            PreToolUse = [
              {
                matcher = "Agent";
                hooks = [ (hook "budget.sh PreToolUse") ];
              }
            ];
            SubagentStop = on "subagent-stop.sh";
          };
        };

        home.file = {
          ".claude/subagent-stop.sh" = {
            executable = true;
            text = b.readFile ./_scripts/subagent-stop.sh;
          };
          ".claude/budget.sh" = {
            executable = true;
            text = b.readFile ./_scripts/budget.sh;
          };
          ".claude/load-direnv.sh" = {
            executable = true;
            text = b.readFile ./_scripts/load-direnv.sh;
          };
        };
      };
  };

  # Opt-in claude-usage-limit helper
  yen.aspects.ai-claude-session-tools = {
    homeManager =
      { pkgs, ... }:
      {
        home.packages = [
          (pkgs.writeShellApplication {
            name = "claude-usage-limit";
            runtimeInputs = [ pkgs.python3 ];
            text = ''exec python3 ${./_scripts/claude_usage_limit.py} "$@"'';
          })
        ];
      };
  };
}
