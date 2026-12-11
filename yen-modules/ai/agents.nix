# Coding agents and tools from llm-agents: `ai.pi`, `ai.opencode`, `ai.fx` (terminal)
{ yen, inputs, ... }:
let
  llmPackage =
    name:
    { pkgs, ... }:
    {
      home.packages = [ (yen.helpers.perSystem pkgs inputs.llm-agents).packages.${name} ];
    };
in
{
  yen.aspects.ai = {
    pi.homeManager = llmPackage "pi";
    opencode.homeManager = llmPackage "opencode";
    fx.homeManager = llmPackage "fx";
  };
}
