# Unified harness-agnostic AI schema: data kind `aiHarness`, shared user sinks
# (`claude`, `ai-mcp`, `ai-skills`, `ai-agents`, `ai-rules`, `ai-context`, `ai-memory`,
# `ai-marketplaces`, `ai-plugins`), and skill/MCP helpers.
# Both `yen.kits.ai-claude` and `yen.kits.ai-antigravity` consume these exact same sinks independently!
{
  yen,
  types,
  reduce,
  lib,
  ...
}:
let
  b = builtins;

  skillDirs =
    dir:
    lib.concatMapAttrs (
      name: kind:
      lib.optionalAttrs (kind == "directory" && b.pathExists "${dir}/${name}/SKILL.md") {
        ${name} = "${dir}/${name}";
      }
    ) (b.readDir dir);

  skillRepo = src: if b.pathExists "${src}/skills" then skillDirs "${src}/skills" else { };

  evalAiMcp =
    ctx: entries: lib.mergeAttrsList (map (e: if lib.isFunction e then e ctx else e) entries);
in
{
  yen.helpers = {
    inherit
      skillDirs
      skillRepo
      evalAiMcp
      ;
  };

  # Data-only AI harness references (zero string enums!)
  yen.kinds.aiHarness = { };
  yen.aiHarness = {
    claude-code = { };
    antigravity = { };
  };

  yen.kinds.user.sinks = {
    claude = {
      reduce = reduce.layers;
      allowOrphan = true;
    };
    ai-mcp = {
      reduce = reduce.list;
      allowOrphan = true;
    };
    ai-skills = {
      reduce = reduce.merge;
      allowOrphan = true;
    };
    ai-agents = {
      reduce = reduce.merge;
      allowOrphan = true;
    };
    ai-rules = {
      reduce = reduce.merge;
      allowOrphan = true;
    };
    ai-context = {
      reduce = reduce.last;
      allowOrphan = true;
    };
    ai-memory = {
      reduce = reduce.merge;
      allowOrphan = true;
    };
    ai-marketplaces = {
      reduce = reduce.merge;
      allowOrphan = true;
      of = types.attrsOf types.str;
    };
    ai-plugins = {
      reduce = reduce.merge;
      allowOrphan = true;
      of = types.attrsOf types.bool;
    };
  };

  yen.aspects.ai-llm-inputs = {
    at = yen.root;
    flake-file.inputs = {
      llm-agents = {
        url = "github:numtide/llm-agents.nix";
        inputs = {
          bun2nix.follows = "bun2nix";
          flake-parts.follows = "flake-parts";
          nixpkgs.follows = "nixpkgs";
          systems.follows = "systems";
          treefmt-nix.follows = "treefmt-nix";
        };
      };
      bun2nix = {
        url = "github:Mic92/bun2nix";
        inputs = {
          flake-parts.follows = "flake-parts";
          nixpkgs.follows = "nixpkgs";
          systems.follows = "nix-systems";
          treefmt-nix.follows = "treefmt-nix";
        };
      };
      nix-systems.url = "github:nix-systems/default";
      systems.url = "github:nix-systems/default";
    };
  };
}
