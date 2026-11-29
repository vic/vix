# dev-tools: opt-in general developer CLI tools.
{
  yen.aspects.dev-tools = {
    homeManager =
      { pkgs, ... }:
      {
        home.packages = [
          pkgs.diffnav
          pkgs.gh
          pkgs.hyperfine
          pkgs.jq
          pkgs.difftastic
        ];
      };
  };
}
