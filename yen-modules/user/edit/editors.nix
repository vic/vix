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
      romacs = {
        url = "github:romacs-org/romacs";
        inputs.nixpkgs.follows = "nixpkgs";
        inputs.flake-parts.follows = "flake-parts";
        inputs.rust-overlay.follows = "rust-overlay";
        inputs.home-manager.follows = "home-manager";
      };
      rscode = {
        url = "github:rokartur/rscode";
        inputs.nixpkgs.follows = "nixpkgs";
      };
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
      let
        romacsSrc = (yen.helpers.perSystem pkgs inputs.romacs).packages.default;
        # Romacs (emacs 32) cannot share Doom's byte-code and profile init with emacs 31, so it
        # gets its own Doom checkout; both read the same user config in ~/.config/doom.
        doomDir = "$HOME/.config/romacs-doom";
        # romacs ships bin/emacs and share/emacs/site-lisp, which collide with the normal
        # emacs in the profile. Expose only the romacs* wrappers, desktop entry and icons.
        # bin/romacs adds --loadup: without it romacs runs stand-ins, not GNU's Lisp.
        romacs = pkgs.runCommand "romacs-wrappers" { } ''
          src=${romacsSrc}
          mkdir -p $out/bin $out/share
          for f in $src/bin/romacs*; do
            [ "$(basename "$f")" = romacs ] || ln -s "$f" "$out/bin/$(basename "$f")"
          done
          {
            echo '#!${pkgs.runtimeShell}'
            echo 'exec ${romacsSrc}/bin/romacs --loadup "$@"'
          } > $out/bin/romacs
          chmod +x $out/bin/romacs
          for d in applications icons; do
            [ -e "$src/share/$d" ] && ln -s "$src/share/$d" "$out/share/$d"
          done
        '';
        # Emacs 32 (romacs) lacks `autoload.el` and rejects `--no-site-file`, both used by Doom's
        # CLI. Reuse Emacs 31's obsolete autoload.el, adapting `make-autoload` to the 3-4
        # argument form of `loaddefs-generate--make-autoload`.
        autoloadShim = pkgs.runCommand "romacs-autoload-shim" { } ''
          mkdir -p $out
          zcat ${pkgs.emacs}/share/emacs/*/lisp/obsolete/autoload.el.gz > $out/autoload.el
          cat >> $out/autoload.el <<'EOF'

          (defun make-autoload (form load-name &optional expansion)
            "Emacs 31 arity over Emacs 32 `loaddefs-generate--make-autoload'."
            (loaddefs-generate--make-autoload form load-name load-name expansion))
          (provide 'autoload)
          EOF
        '';
        # Stands in for `emacs` in Doom's CLI: drops --no-site-file, and puts the shim on the
        # load path of every --batch run.
        romacsCli = pkgs.writeShellScript "romacs-cli" ''
          n=$#
          while [ "$n" -gt 0 ]; do
            a=$1; shift; n=$((n - 1))
            case "$a" in
              --no-site-file) ;;
              --batch) set -- "$@" --batch --eval "(add-to-list 'load-path \"${autoloadShim}\")" ;;
              *) set -- "$@" "$a" ;;
            esac
          done
          exec ${romacsSrc}/bin/romacs "$@"
        '';
        # GNU Emacs Lisp files that romacs does not ship (gnus, calc, buff-menu,
        # term/tty-colors, ...), as source. Doom packages require some of them.
        gnuLispFill = pkgs.runCommand "romacs-gnu-lisp-fill" { } ''
          r=${romacsSrc}/share/romacs/lisp
          cd ${pkgs.emacs}/share/emacs/*/lisp
          find . \( -name '*.el' -o -name '*.el.gz' \) | while read -r f; do
            el=''${f%.gz}
            if [ -e "$r/$el" ] || [ -e "$out/$el" ]; then continue; fi
            mkdir -p "$out/$(dirname "$el")"
            case "$f" in
              *.gz) zcat "$f" > "$out/$el" ;;
              *) cp "$f" "$out/$el" ;;
            esac
          done
        '';
        # romacs loads ~/.config/romacs/init.el as the user init, then runs after-init-hook,
        # emacs-startup-hook and window-setup-hook. Each form below closes one gap between
        # romacs and GNU Emacs that Doom hits.
        romacsInit = ''
          ;;; init.el --- Boot Doom Emacs on romacs  -*- lexical-binding: t -*-

          ;; Doom sets its own defaults.
          (romacs-defaults-mode -1)
          ;; romacs preloads which-key and GNU does not: Doom's `after! which-key' would run
          ;; before Doom defines `doom-localleader-key'.
          (setq features (delq 'which-key features))
          ;; GNU Lisp that romacs does not ship, after romacs's own so that its files win.
          (let ((fill "${gnuLispFill}"))
            (setq load-path
                  (append load-path (list fill)
                          (seq-filter #'file-directory-p (directory-files-recursively fill "" t)))))
          ;; GNU's loadup.el preloads these; doom-themes and Doom's popup module use them.
          (load "term/tty-colors" nil t)
          (load "buff-menu" nil t)
          ;; GNU's compiler macro on `eval-after-load' (subr.el) makes a quoted FORM a lambda
          ;; that load-time expansion expands in the file that registers it. romacs applies no
          ;; compiler macros on load, so `modulep!' and `file!' in use-package :config bodies
          ;; would expand later, outside their module.
          (advice-add 'eval-after-load :filter-args
                      (lambda (args)
                        (let ((form (nth 1 args)))
                          (if (functionp form)
                              args
                            (list (car args)
                                  (eval `(lambda () ,(macroexpand-all form)) lexical-binding))))))
          ;; Doom, loaded as GNU's startup loads early-init.el and then the init file.
          (setq user-emacs-directory (expand-file-name "~/.config/romacs-doom/"))
          (load (expand-file-name "early-init.el" user-emacs-directory) nil t t)
          (let ((init-file-user (or init-file-user "")))
            (startup--load-user-init-file nil nil nil))
          ;; Doom puts its bin/ (shell scripts such as bin/org-capture) on load-path. GNU's
          ;; autoload loads skip names without a suffix; romacs fails on them. Search bin/ last.
          (let ((bin (expand-file-name "bin/" doom-emacs-dir)))
            (setq load-path (append (delete bin load-path) (list bin))))
          ;; Doom finalizes after GNU's `command-line-1', which romacs does not run.
          (add-hook 'emacs-startup-hook #'doom-finalize -100)
        '';
        # Runs Doom's CLI (sync, doctor, ...) for the romacs checkout.
        romacsDoom = pkgs.writeShellScriptBin "romacs-doom" ''
          export EMACS=${romacsCli}
          exec "${doomDir}/bin/doom" "$@"
        '';
        # Manual, not an activation hook: first run clones and builds Doom (slow, networked).
        romacsDoomInstall = pkgs.writeShellApplication {
          name = "romacs-doom-install";
          runtimeInputs = [
            pkgs.git
            pkgs.ripgrep
            pkgs.openssh
          ];
          text = ''
            export EMACS=${romacsCli}
            d="${doomDir}"
            if [ ! -d "$d/.git" ]; then
              git clone --depth 1 https://github.com/doomemacs/doomemacs "$d"
            fi
            cd "$d"
            git fetch --depth 1 origin ${inputs.doom-emacs.rev}
            git reset --hard ${inputs.doom-emacs.rev}
            # Doom keeps its modules in the sources/doom+ submodule; `install --no-install` skips it.
            git submodule update -f --init --recursive --depth 1
            # romacs compiles every library on load-path, but GNU only interprets Doom's own
            # files, and they depend on it. Keep Doom's core and modules on source.
            for f in lisp/.dir-locals.el modules/.dir-locals.el sources/doom+/.dir-locals-2.el; do
              echo '((nil . ((no-byte-compile . t))))' > "$f"
            done
            bin/doom install --no-config --no-env --no-install --aot
            bin/doom sync -e --force
          '';
        };
      in
      {
        home.packages = [
          pkgs.zed-editor
          pkgs.vscode
          pkgs.lapce
          (yen.helpers.perSystem pkgs inputs.rscode).packages.default
          romacs
          romacsDoomInstall
          romacsDoom
        ];
        xdg.configFile."romacs/init.el".text = romacsInit;
        home.file.".config/fish/conf.d/vscode-vim.fish".text = ''
          if test "$VSCODE_INJECTION" = "1"
            set -x VISUAL code
          end
        '';
      };
  };
}
