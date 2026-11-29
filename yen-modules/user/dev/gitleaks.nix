# dev-gitleaks: opt-in gitleaks secret scanner + repo-wide flake check.
{ yen, inputs, ... }:
{
  yen.aspects.dev-gitleaks = {
    homeManager =
      { pkgs, ... }:
      {
        home.packages = [ pkgs.gitleaks ];
      };
  };

  yen.aspects.gitleaks-check = {
    at = yen.system.x86_64-linux;
    checks =
      { system, ... }:
      {
        ${system.name}.gitleaks =
          system.legacyPackages.runCommand "gitleaks"
            { nativeBuildInputs = [ system.legacyPackages.gitleaks ]; }
            ''
              gitleaks dir --no-banner --redact ${inputs.self} && touch $out
            '';
      };
  };
}
