{ yen, inputs, ... }:
{
  yen.aspects.ai-antigravity = {
    at = yen.aspects.vic-headless;
    unfree = [
      "antigravity-cli"
      "antigravity-ide"
      "antigravity-hub"
    ];
    homeManager = { pkgs, ... }:
    let
       llm = (yen.helpers.perSystem pkgs inputs.llm-agents).packages;
    in {
      home.packages = [
        llm.antigravity-cli
        llm.antigravity-hub
      ];

        # Antigravity IDE (nixpkgs antigravity-ide; the `antigravity` alias warns).
        programs.antigravity = {
          enable = true;
        };

    };
  };
}
