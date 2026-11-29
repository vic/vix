# edit-editors & edit-vscode-server: opt-in GUI editors (Zed, VS Code) and vscode-server.
{
  yen,
  inputs,
  ...
}:
{
  yen.aspects.edit-vscode-server = {
    at = yen.aspects.edit-editors;
    homeManager =
      { pkgs, ... }:
      {
        imports = [ "${inputs.vscode-server}/modules/vscode-server/home.nix" ];
        services.vscode-server = {
          enable = true;
          nodejsPackage = pkgs.nodejs_latest;
          extraRuntimeDependencies = [
            pkgs.curl
            pkgs.wget
          ];
        };
      };
  };

  yen.aspects.edit-editors = {
    flake-file.inputs = {
      vscode-server = {
        url = "github:nix-community/nixos-vscode-server";
        inputs.flake-parts.follows = "flake-parts";
      };
      flake-parts = {
        url = "github:hercules-ci/flake-parts";
        inputs.nixpkgs-lib.follows = "nixpkgs-lib";
      };
      nixpkgs-lib.follows = "nixpkgs";
    };
    unfree = [
      "cursor"
      "vscode"
    ];
    homeManager =
      { pkgs, ... }:
      {
        home.packages = [
          pkgs.zed-editor
          pkgs.vscode
        ];
        home.file.".config/fish/conf.d/vscode-vim.fish".text = ''
          if test "$VSCODE_INJECTION" = "1"
            set -x VISUAL code
          end
        '';
      };
  };
}
