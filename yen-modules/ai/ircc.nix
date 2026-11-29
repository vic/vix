# ai-ircc: opt-in local IRC-like chat between AI agent sessions + MCP server (Linux only).
{
  yen,
  inputs,
  lib,
  ...
}:
{
  yen.aspects.ai-ircc = {
    flake-file.inputs.ircc = {
      url = "github:vic/ircc";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ai-mcp =
      { pkgs, ... }:
      lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux (
        let
          ircc = (yen.helpers.perSystem pkgs inputs.ircc).packages.default;
        in
        {
          ircc = {
            type = "stdio";
            command = lib.getExe' ircc "ircc";
            args = [ "mcp" ];
          };
        }
      );
    homeLinux =
      { pkgs, ... }:
      {
        home.packages = [ (yen.helpers.perSystem pkgs inputs.ircc).packages.default ];
      };
  };
}
