# Coding agents and tools from llm-agents: `ai.pi`, `ai.opencode`, `ai.fx` (terminal), `ai.t3code-gui` (graphical users only).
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

    # t3code is an electron app: the no-gui check keeps it off headless homes.
    t3code-gui = {
      at = yen.aspects.user.gui;
      homeManager = llmPackage "t3code";
    };
  };
}
