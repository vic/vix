# Opt-in reusable AI skill bundles emitting into the harness-agnostic `ai-skills` sink
# (automatically available in both Claude Code and Antigravity/Gemini CLI).
{
  yen,
  inputs,
  ...
}:
let
  inherit (yen.helpers) skillDirs skillRepo skillPacks;
in
{
  yen.aspects.ai-skills-core = {
    flake-file.inputs.skills = {
      url = "github:vic/skills";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        yen.follows = "yen";
      };
    };
    claude-allow = [ "Bash(~/.claude/skills/*)" ];
    ai-skills = skillPacks inputs.skills;
    homeManager =
      { pkgs, ... }:
      {
        home.packages = [
          pkgs.ast-grep
          pkgs.ripgrep
        ];
      };
  };

  yen.aspects.ai-skills-gstack = {
    flake-file.inputs = {
      gstack = {
        url = "github:garrytan/gstack";
        flake = false;
      };
      one-skill-to-rule-them-all = {
        url = "github:rebelytics/one-skill-to-rule-them-all";
        flake = false;
      };
    };
    git-ignores = [ ".gstack/" ];
    claude-allow = [
      "Bash(bun run *)"
      "Bash(bun *)"
    ];
    ai-skills = (skillDirs inputs.gstack) // {
      gstack = "${inputs.gstack}";
      task-observer = "${inputs.one-skill-to-rule-them-all}";
    };
    homeManager =
      { pkgs, ... }:
      {
        home.packages = [ pkgs.bun ];
      };
  };

  yen.aspects.ai-skills-egm = {
    flake-file.inputs.egm = {
      url = "github:google/elephant-goldfish-model";
      flake = false;
    };
    ai-skills = skillRepo inputs.egm;
  };

  yen.aspects.ai-skills-yen = {
    ai-skills = skillRepo inputs.yen;
  };
}
