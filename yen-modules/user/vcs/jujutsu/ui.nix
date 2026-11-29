# vcs-jj-ui: opt-in Jujutsu delta pager and nvim DiffEditor settings.
{
  yen.aspects.vcs-jj-ui = {
    homeManager =
      { pkgs, ... }:
      let
        diff-formatter = [
          (pkgs.lib.getExe pkgs.delta)
          "$left"
          "$right"
        ];
      in
      {
        programs.jujutsu.settings = {
          ui = {
            default-command = [
              "status"
              "--no-pager"
            ];
            inherit diff-formatter;
            diff-editor = [
              "nvim"
              "-c"
              "DiffEditor $left $right $output"
            ];
            conflict-marker-style = "git";
            movement.edit = false;
          };
          "--scope" = [
            {
              "--when".commands = [
                "diff"
                "show"
              ];
              ui.pager = [
                (pkgs.lib.getExe pkgs.delta)
                "--line-numbers"
              ];
              ui.diff-formatter = diff-formatter;
            }
          ];
        };
      };
  };
}
