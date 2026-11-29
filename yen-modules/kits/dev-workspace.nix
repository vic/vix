# Native Yen kit `dev-workspace`: composable developer workstation bundle with 3 roles (`headless`, `full`, `gui`).
# Bind any role to your user tiers and suppress individual capabilities via `drop = [ yen.aspects.<name> ]`,
# or skip the kit and `use = [ ... ]` individual aspects directly!
{
  yen,
  at,
  ...
}:
{
  yen.kits.dev-workspace.roles = {
    headless = { };
    full = { };
    gui = { };
  };

  yen.aspects.dev-workspace-headless = {
    at = yen.kits.dev-workspace.roles.headless;
    use = [
      yen.aspects.user-nix-index
      yen.aspects.user-nix-registry
      yen.aspects.shell-carapace
      yen.aspects.shell-cli-tools
      yen.aspects.shell-direnv
      yen.aspects.shell-fish
      yen.aspects.dev-nix
      yen.aspects.edit-nvim
      yen.aspects.vcs-git
      yen.aspects.vcs-jj
      yen.aspects.sys-fonts
      yen.aspects.sys-hm-cli
    ];
  };

  yen.aspects.dev-workspace-full = {
    at = yen.kits.dev-workspace.roles.full;
    use = [
      yen.aspects.dev-tools
      yen.aspects.dev-gh-dash
      yen.aspects.dev-gitleaks
      yen.aspects.dev-nix-sweep
    ];
  };

  yen.aspects.dev-workspace-gui = {
    at = yen.kits.dev-workspace.roles.gui;
    use = [
      yen.aspects.edit-emacs
      yen.aspects.edit-nvim-gui
      yen.aspects.sys-desktop-tools
    ];
  };

  yen.aspects.dev-workspace-full-gui = {
    at = at.all [
      yen.kits.dev-workspace.roles.full
      yen.kits.dev-workspace.roles.gui
    ];
    use = [
      yen.aspects.shell-terminals
      yen.aspects.edit-browsers
      yen.aspects.edit-editors
    ];
  };
}
