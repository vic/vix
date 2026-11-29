# ai-plugins-standard: opt-in curated Claude Code plugin marketplaces & plugins
# emitting into the `ai-marketplaces` and `ai-plugins` sinks (store-pinned by `yen.kits.ai-claude`).
let
  marketplaces = {
    superpowers-extended-cc-marketplace = "github:pcvelz/superpowers";
    ponytail = "github:dietrichgebert/ponytail";
    mattpocock = "github:mattpocock/skills";
    diagram-design = "github:cathrynlavery/diagram-design";
    ui-ux-pro-max-skill = "github:nextlevelbuilder/ui-ux-pro-max-skill";
    claude-plugins-official = "github:anthropics/claude-plugins-official";
    caveman = "github:JuliusBrussee/caveman";
  };
in
{
  yen.aspects.ai-plugins-standard = {
    flake-file.inputs = builtins.mapAttrs (_: url: {
      inherit url;
      flake = false;
    }) marketplaces;
    ai-marketplaces = marketplaces;
    ai-plugins = {
      "superpowers-extended-cc@superpowers-extended-cc-marketplace" = true;
      "ponytail@ponytail" = true;
      "mattpocock-skills@mattpocock" = true;
      "diagram-design@diagram-design" = true;
      "ui-ux-pro-max@ui-ux-pro-max-skill" = true;
      "commit-commands@claude-plugins-official" = true;
      "skill-creator@claude-plugins-official" = true;
      "code-simplifier@claude-plugins-official" = true;
      "rust-analyzer-lsp@claude-plugins-official" = true;
      "caveman@caveman" = true;
    };
  };
}
