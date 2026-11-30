# Native Yen kit `ai-mcp-yen`: exposes Yen's MCP server into the unified `ai-mcp` sink
# (deriving YEN_FLEET/YEN_FLAKE from `settings` or falling back to `place.checkout`).
{
  yen,
  inputs,
  ...
}:
{
  yen.kits.ai-mcp-yen.roles.user = {
    settings = {
      fleetPath = yen.types.maybe yen.types.str;
      flakeUri = yen.types.maybe yen.types.str;
    };
    ai-mcp =
      {
        scope,
        settings,
        pkgs,
        lib,
        ...
      }:
      (
        fleet:
        lib.optionalAttrs (fleet != null && builtins.pathExists (inputs.yen + "/mcp/package.nix")) {
          yen = {
            type = "stdio";
            command = lib.getExe (pkgs.callPackage (inputs.yen + "/mcp/package.nix") { });
            env = {
              YEN_FLEET = fleet;
              YEN_FLAKE = if settings.flakeUri != null then settings.flakeUri else "path:${fleet}";
            };
          };
        }
      )
        (
          if settings.fleetPath != null then
            settings.fleetPath
          else
            (yen.helpers.place scope).checkout or null
        );
  };
}
