# Vic's personal subagents, skills, context, and memory emitted into the harness-agnostic AI sinks
# (`ai-agents`, `ai-skills`, `ai-context`, `ai-memory`) — shared by both Claude Code and Antigravity!
{ yen, lib, ... }:
let
  byName = dir: f: lib.mapAttrs' f (builtins.readDir dir);
  quipuTools = lib.concatStringsSep ", " (import ../../../../yen-modules/ai/_quipu.nix).tools;
  withQuipu =
    file:
    builtins.replaceStrings
      [ "\ntools: " "\nskills: " ]
      [ "\ntools: ${quipuTools}, " "\nskills: vic-stack, " ]
      (builtins.readFile file);
in
{
  yen.aspects.ai-vic-agents = {
    at = yen.aspects.vic-headless;
    ai-agents = byName ./agents (
      file: _: lib.nameValuePair (lib.removeSuffix ".md" file) (withQuipu ./agents/${file})
    );
    ai-skills = byName ./skills (name: _: lib.nameValuePair name ./skills/${name});
    ai-context = ./memory/CLAUDE.md;
    ai-memory."RTK.md" = ./memory/RTK.md;
  };
}
