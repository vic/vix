# Unified harness-agnostic AI schema: data kind `aiHarness`, shared user sinks
# (`claude`, `ai-mcp`, `ai-skills`, `ai-agents`, `ai-rules`, `ai-context`, `ai-memory`,
# `ai-marketplaces`, `ai-plugins`), and skill/MCP helpers.
# Both `yen.kits.ai-claude` and `yen.kits.ai-antigravity` consume these exact same sinks independently!
{
  yen,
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

  # A repo whose `skills/` holds packs (`skills/<pack>/<skill>/SKILL.md`), e.g. github:vic/skills.
  skillPacks =
    src:
    lib.mergeAttrsList (
      lib.mapAttrsToList (
        pack: kind: lib.optionalAttrs (kind == "directory") (skillDirs "${src}/skills/${pack}")
      ) (b.readDir "${src}/skills")
    );

  evalAiMcp =
    ctx: entries: lib.mergeAttrsList (map (e: if lib.isFunction e then e ctx else e) entries);
in
{
  yen.helpers = {
    inherit
      skillDirs
      skillRepo
      skillPacks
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
      reduce = yen.reduce.layers;
      allowOrphan = true;
    };
    ai-mcp = {
      reduce = yen.reduce.list;
      allowOrphan = true;
    };
    ai-skills = {
      reduce = yen.reduce.merge;
      allowOrphan = true;
    };
    ai-agents = {
      reduce = yen.reduce.merge;
      allowOrphan = true;
    };
    ai-rules = {
      reduce = yen.reduce.merge;
      allowOrphan = true;
    };
    ai-context = {
      reduce = yen.reduce.last;
      allowOrphan = true;
    };
    ai-memory = {
      reduce = yen.reduce.merge;
      allowOrphan = true;
    };
    ai-marketplaces = {
      reduce = yen.reduce.merge;
      allowOrphan = true;
      of = yen.types.attrsOf yen.types.str;
    };
    ai-plugins = {
      reduce = yen.reduce.merge;
      allowOrphan = true;
      of = yen.types.attrsOf yen.types.bool;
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
