# envs: the tools of each language. An env lists its languages (`yen.env.goenv.langs = [ "go" ];`) and the aspect
# `env-<lang>` gives that language's tools to every env that lists it. This table is also the type of `langs`.
{ yen, inputs, ... }:
let
  # language: nixpkgs of the env's system -> its tools
  tools = {
    c = p: [
      p.gcc
      p.gnumake
      p.pkg-config
    ];
    go = p: [
      p.go
      p.gopls
    ];
    nix = p: [
      p.nixd
      p.nixfmt
      p.nil
      p.npins
      p.nix-unit
      p.nh
      p.cachix
      p.just
      p.statix
      p.deadnix
    ];
    node = p: [
      p.nodejs
      p.pnpm
      p.yarn
      p.bun
      p.typescript
    ];
    python = p: [
      p.python3
      p.uv
    ];
    # the rust-overlay stable toolchain
    rust =
      p:
      let
        r = p.extend (import inputs.rust-overlay);
      in
      [
        (r.rust-bin.stable.latest.default.override {
          extensions = [
            "rust-src"
            "rust-analyzer"
            "clippy"
            "rustfmt"
          ];
        })
        r.bacon
        r.wasm-pack
        r.wasm-bindgen-cli
      ];
  };
  # the flake inputs a language's tools read
  inputsOf.rust.rust-overlay = {
    url = "github:oxalica/rust-overlay";
    inputs.nixpkgs.follows = "nixpkgs";
  };
  langs = builtins.attrNames tools;
in
{
  yen.kinds.env.fields.langs = yen.lib.listOf (yen.lib.enum langs);
  yen.aspects = builtins.listToAttrs (
    map (lang: {
      name = "env-${lang}";
      value = {
        at = yen.helpers.envHas lang;
        env-packages = { env, ... }: tools.${lang} env.system.legacyPackages;
      }
      // (if inputsOf ? ${lang} then { flake-file.inputs = inputsOf.${lang}; } else { });
    }) langs
  );
}
