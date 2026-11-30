# Native Yen kit `repo-clean`: disk-reclaiming build cleaner (`kondo`) and stale `jj` workspace pruner.
{
  yen,
  ...
}:
{
  yen.kits.repo-clean.roles.user = {
    settings = {
      reposDir = yen.types.opt yen.types.str "hk";
      prefix = yen.types.opt yen.types.str "repo";
    };
    homeManager =
      { pkgs, settings, ... }:
      (clean-builds: prune-ws: {
        home.packages = [
          pkgs.kondo
          clean-builds
          prune-ws
        ];
      })
        (pkgs.writeShellApplication {
          name = "${settings.prefix}-clean-builds";
          runtimeInputs = [ pkgs.kondo ];
          text = ''
            # interactive per project; pass --all to skip asking, -n to list only
            age=''${1:-2w}
            [ $# -gt 0 ] && shift
            kondo --older "$age" "$@" "$HOME/${settings.reposDir}"
          '';
        })
        (
          pkgs.writeShellApplication {
            name = "${settings.prefix}-prune-ws";
            runtimeInputs = [
              pkgs.jujutsu
              pkgs.coreutils
            ];
            text = ''
              # stale = jj workspace, empty @, parent already landed/pushed. dry run unless --yes
              yes=''${1:-}
              for d in "''${XDG_RUNTIME_DIR:-/tmp}"/jj-ws/*/*/ "$HOME/${settings.reposDir}"/workspace/*/; do
                [ -e "$d" ] || continue
                d=''${d%/}
                [ -d "$d/.jj" ] || { echo "keep $d: not a jj workspace"; continue; }
                if [ -n "$(jj -R "$d" log -r '@ ~ empty()' --no-graph -T '"x"' 2>&1)" ]; then
                  echo "keep $d: working copy has changes"; continue
                fi
                if [ -n "$(jj -R "$d" log -r '@- ~ ::(trunk() | remote_bookmarks())' --no-graph -T '"x"' --ignore-working-copy 2>&1)" ]; then
                  echo "keep $d: parent not landed or pushed"; continue
                fi
                echo "stale $d"
                if [ "$yes" = --yes ]; then
                  (cd "$d" && jj workspace forget)
                  rm -rf "$d"
                fi
              done
            '';
          }
        );
  };
}
