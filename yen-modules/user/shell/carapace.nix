# shell-carapace: opt-in multi-shell completions with fish integration.
{
  yen.aspects.shell-carapace = {
    homeManager.programs.carapace = {
      enable = true;
      enableFishIntegration = true;
    };
  };
}
