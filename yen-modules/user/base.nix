# base: opt-in nix-index + comma, empty nix.registry, and trash-put HM backup on Linux hosts with users.
{
  yen,
  inputs,
  ...
}:
{
  yen.aspects.user-nix-index = {
    flake-file.inputs.nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    homeManager = {
      imports = [ inputs.nix-index-database.homeModules.nix-index ];
      programs.nix-index.enable = true;
      programs.nix-index.enableFishIntegration = true;
      programs.nix-index-database.comma.enable = true;
    };
  };

  yen.aspects.user-nix-registry = {
    homeManager.nix.registry = { };
  };

  yen.aspects.hm-backup-trash = {
    at = yen.at.all [
      yen.kinds.linux
      (yen.at.has yen.kinds.user)
    ];
    nixos = { pkgs, ... }: { home-manager.backupCommand = "${pkgs.trash-cli}/bin/trash-put"; };
  };
}
