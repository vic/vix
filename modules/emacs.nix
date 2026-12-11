# Vic's Emacs distributions (`spc` and `doom`). Schema lives in `yen-modules/editors/emacs.nix`.
{
  yen,
  inputs,
  ...
}:
let
  doomRev = inputs.doom-emacs.rev;
in
{
  yen.emacs.spc = {
    wrapper = "SPC";
    fish = {
      mg = "spc u SPC gg -r \"$PWD\" RET";
      spc = "SPC $argv -- -nw";
      vspc = "SPC $argv -- -c";
    };
  };

  yen.emacs.doom = {
    initDir = "~/.config/emacs";
    daemon = true;
    configDots = "config/doom";
    bins = {
      doom = ''exec $HOME/.config/emacs/bin/doom "$@"'';
      doomscript = ''exec $HOME/.config/emacs/bin/doomscript "$@"'';
      d = ''exec emacsclient -nw -a "doom run -nw --"  "$@"'';
    };
    bootstrap = ''
      set -e
      if test -f "$HOME"/.config/emacs/.local/etc/@/init*.el; then
        doom_rev="$(rg "put 'doom 'revision '\"(\w+)\"" \
          "$HOME"/.config/emacs/.local/etc/@/init*.el -or '$1' || true)"
      fi
      if test "''${doom_rev:-}" = "${doomRev}" -a -d "$HOME/.config/emacs/sources/doom+/modules"; then
        echo "DOOM Emacs already at revision ${doomRev}"
        exit 0
      fi
      (
        echo "DOOM Emacs obtaining revision ${doomRev}"
        if ! test -d "$HOME/.config/emacs/.git"; then
          git clone --depth 1 https://github.com/doomemacs/doomemacs \
            "$HOME/.config/emacs"
        fi
        cd "$HOME/.config/emacs"
        git fetch --depth 1 origin "${doomRev}"
        git reset --hard "${doomRev}"
        # Doom keeps its modules in the sources/doom+ submodule; `install --no-install` skips it.
        git submodule update -f --init --recursive --depth 1
        bin/doom install --no-config --no-env --no-install --aot
        echo "DOOM Emacs updated to revision ${doomRev}"
        bin/doom sync -e --force
      )
    '';
  };

  yen.aspects.emacs-inputs = {
    at = yen.root;
    flake-file.inputs = {
      doom-emacs = {
        url = "github:doomemacs/doomemacs";
        flake = false;
      };
      SPC = {
        url = "github:vic/SPC";
        inputs = {
          bats-assert.follows = "bats-assert";
          bats-support.follows = "bats-support";
          blueprint.follows = "blueprint";
          nixpkgs.follows = "nixpkgs";
          treefmt-nix.follows = "treefmt-nix";
        };
      };
      bats-assert = {
        url = "github:bats-core/bats-assert";
        flake = false;
      };
      bats-support = {
        url = "github:ztombol/bats-support";
        flake = false;
      };
      blueprint = {
        url = "github:numtide/blueprint";
        inputs.nixpkgs.follows = "nixpkgs";
        inputs.systems.follows = "systems";
      };
      systems.url = "github:nix-systems/default";
    };
  };
}
