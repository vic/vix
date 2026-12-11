# Independent opt-in AI code-discovery & token-economy capabilities:
# `ai-mcp-codebase-memory`, `ai-mcp-quipu`, `ai-mcp-codegraph`, `ai-tools-rtk`, `ai-tools-beads`.
# Each emits into the harness-agnostic `ai-mcp` sink so Claude Code and Antigravity both receive them!
{
  yen,
  inputs,
  lib,
  ...
}:
let
  kb = import ./_quipu.nix;
  # quipu >= 0.19 holds a single-writer lock on its store, so one server owns it and every
  # session talks MCP over HTTP to that server (web UI at the same address).
  quipuBind = "127.0.0.1:8088";

  hookOf = command: [
    {
      hooks = [
        {
          type = "command";
          inherit command;
        }
      ];
    }
  ];

  discovery = ''
    Code discovery: prefer codebase-memory-mcp (search_graph, trace_path,
    get_code_snippet, query_graph, search_code) over grep for languages the index
    covers. Confirm coverage with a known-positive symbol query, never from
    get_architecture's languages field (it omits Nix). CALLS edges miss
    attrset-mediated Nix calls, so ZERO CALLERS IS NOT EVIDENCE OF DEAD CODE:
    cross-check with Grep before concluding or deleting. Never pass `mode` to
    index_repository: fast/moderate silently skip dirs named docs, scripts,
    tools, bin, build. Use Grep/Glob/Read for text and configs.
  '';
in
{
  yen.aspects.ai-mcp-codebase-memory = {
    git-ignores = [
      ".serena"
      ".cbmignore"
    ];
    ai-mcp =
      { pkgs, ... }:
      {
        codebase-memory = {
          type = "stdio";
          command = lib.getExe pkgs.codebase-memory-mcp;
        };
      };
    homeManager =
      { config, pkgs, ... }:
      let
        cbm = pkgs.codebase-memory-mcp;
      in
      {
        home.packages = [ cbm ];
        home.activation.cbmAutoIndex = config.lib.dag.entryAfter [ "writeBoundary" ] ''
          run ${lib.getExe cbm} config set auto_index true || true
        '';
        programs.claude-code.settings.hooks = {
          PreToolUse = [
            {
              matcher = "Grep|Glob";
              hooks = [
                {
                  type = "command";
                  command = "${lib.getExe cbm} hook-augment 2>/dev/null; exit 0";
                }
              ];
            }
          ];
          SessionStart = hookOf "${pkgs.writeShellScript "cbm-session-reminder" ''
            cat <<'EOF'
            ${discovery}
            EOF
          ''}";
          SubagentStart = hookOf "${pkgs.writeShellScript "cbm-subagent-reminder" ''
            printf '%s\n' ${
              lib.escapeShellArg (
                builtins.toJSON {
                  hookSpecificOutput = {
                    hookEventName = "SubagentStart";
                    additionalContext = discovery;
                  };
                }
              )
            }
          ''}";
        };
      };
  };

  yen.aspects.ai-mcp-quipu = {
    flake-file.inputs.quipu.url = "github:intigraph/quipu";
    claude-allow = kb.tools;
    git-ignores = [ ".quipu" ];
    ai-skills = yen.helpers.skillRepo inputs.quipu;
    ai-mcp = _: {
      quipu = {
        type = "http";
        url = "http://${quipuBind}/mcp";
      };
    };
    # The one writer of the store; sessions connect to it instead of spawning their own.
    homeLinux =
      { config, pkgs, ... }:
      let
        quipu = inputs.quipu.packages.${pkgs.stdenv.hostPlatform.system}.default;
        quipuDir = "${config.xdg.dataHome}/quipu";
      in
      {
        systemd.user.services.quipu-server = {
          Unit.Description = "Quipu knowledge graph server (MCP + REST + web UI)";
          Service = {
            ExecStart = "${lib.getExe' quipu "quipu-server"} --db ${quipuDir}/quipu.db --bind ${quipuBind}";
            Environment = [ "QUIPU_SIGNING_KEY=${quipuDir}/verifier.pk8" ];
            WorkingDirectory = quipuDir;
            Restart = "on-failure";
            RestartSec = 5;
          };
          Install.WantedBy = [ "default.target" ];
        };
      };
    homeManager =
      { pkgs, ... }:
      let
        quipu = inputs.quipu.packages.${pkgs.stdenv.hostPlatform.system}.default;
      in
      {
        home.packages = [ quipu ];
        # quipu >= 0.19 has no default namespace and refuses writes without one. The store's
        # existing IRIs use the old default; never change this on an existing store.
        xdg.configFile."bobbin/config.toml".text = ''
          [quipu]
          base_ns = "http://aegis.gastown.local/ontology/"
        '';
        programs.claude-code.settings.hooks = {
          SessionStart = hookOf "${pkgs.writeShellScript "quipu-session-reminder" ''
            cat <<'EOF'
            ${kb.instructions}
            EOF
          ''}";
          SubagentStart = hookOf "${pkgs.writeShellScript "quipu-subagent-reminder" ''
            printf '%s\n' ${
              lib.escapeShellArg (
                builtins.toJSON {
                  hookSpecificOutput = {
                    hookEventName = "SubagentStart";
                    additionalContext = kb.instructions;
                  };
                }
              )
            }
          ''}";
        };
      };
  };

  yen.aspects.ai-mcp-codegraph = {
    claude-allow = [ "Bash(codegraph *)" ];
    git-ignores = [ ".codegraph" ];
    ai-mcp =
      { pkgs, ... }:
      let
        llm = (yen.helpers.perSystem pkgs inputs.llm-agents).packages;
      in
      {
        codegraph = {
          type = "stdio";
          command = lib.getExe' llm.codegraph "codegraph";
          args = [
            "serve"
            "--mcp"
          ];
        };
      };
    homeManager =
      { pkgs, ... }:
      let
        llm = (yen.helpers.perSystem pkgs inputs.llm-agents).packages;
      in
      {
        home.packages = [ llm.codegraph ];
      };
  };

  yen.aspects.ai-tools-rtk = {
    git-ignores = [ "/AGENTS.md" ];
    homeManager =
      { pkgs, ... }:
      let
        llm = (yen.helpers.perSystem pkgs inputs.llm-agents).packages;
      in
      {
        home.packages = [ llm.rtk ];
        programs.claude-code.settings.hooks.PreToolUse = [
          {
            matcher = "Bash";
            hooks = [
              {
                type = "command";
                command = "rtk hook claude";
              }
            ];
          }
        ];
      };
  };

  yen.aspects.ai-tools-beads = {
    claude-allow = [ "Bash(br *)" ];
    homeManager =
      { pkgs, ... }:
      let
        llm = (yen.helpers.perSystem pkgs inputs.llm-agents).packages;
      in
      {
        home.packages = [ llm.beads-rust ];
      };
  };
}
