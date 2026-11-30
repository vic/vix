# Generates a concise, scannable root `README.md` directly from the live Vix Yen fleet.
{ yen, ... }:
let
  b = builtins;
  d = yen.helpers.vixDocs;

  allHosts = {
    instances = yen.kinds.host;
  };
  allMacs = {
    instances = yen.kinds.mac;
  };
  allHomes = {
    instances = yen.kinds.home;
  };
  allEnvs = {
    instances = yen.kinds.env;
  };
  allVims = {
    instances = yen.kinds.vim;
  };
  sortNames = xs: b.sort (x: y: x.name < y.name) xs;
in
{
  yen.docPage.readme = {
    title = "vix";
    section = yen.docSection.home;
    order = 1;
    readmeOnly = true;
    summary = "Vic's NixOS, macOS, Home Manager, devShell, and Neovim fleet built cleanly with Yen.";
  };

  yen.aspects.doc-readme = {
    at = yen.docPage.readme;
    cycle =
      { tree, ... }:
      (hosts: macs: homes: envs: vims: {
        tree = [
          allHosts
          allMacs
          allHomes
          allEnvs
          allVims
        ];
        docBody = ''
          # vix

          Vic's real-world Nix fleet built with ${d.yen}.
          One tree of plain Nix modules drives ${toString (b.length hosts)} NixOS hosts, ${toString (b.length macs)} Macs, ${toString (b.length homes)} standalone homes, ${toString (b.length envs)} dev shells, and ${toString (b.length vims)} Neovim profiles.
          Every table on this page and the [Vix documentation site](https://vic.github.io/vix/) is generated live from the fleet itself.

          ## Activate, verify, and query

          ```sh
          # Verify the whole fleet (types, Datalog invariants, reactive guards)
          nix eval .#yen.ok
          nix eval --json .#yen.check.violations

          # Activate NixOS, macOS, or standalone Home Manager
          sudo nixos-rebuild switch --flake .#frodo
          sudo darwin-rebuild switch --flake .#varda
          home-manager switch --flake .#vic@nargun

          # Enter a dev shell or launch a Neovim profile
          nix develop .#rustenv
          nix run .#nvim

          # Run live fleet queries from your terminal
          nix eval --json .#yen.ask.fleetSummary --apply 'f: f {}'
          nix eval --json .#yen.ask.freePort --apply 'f: f { place = "frodo"; }'
          nix eval --json .#yen.ask.featuresOf --apply 'f: f { vim = "nvim"; }'
          ```

          ## Live fleet at a glance

          ${d.table
            [ "Category" "Count" "Instances" ]
            [
              [
                "NixOS hosts"
                (toString (b.length hosts))
                (b.concatStringsSep ", " (map (h: "`${h.name}`") hosts))
              ]
              [
                "macOS machines"
                (toString (b.length macs))
                (b.concatStringsSep ", " (map (m: "`${m.name}`") macs))
              ]
              [
                "Standalone homes"
                (toString (b.length homes))
                (b.concatStringsSep ", " (map (h: "`${h.name}`") homes))
              ]
              [
                "Dev environments"
                (toString (b.length envs))
                (b.concatStringsSep ", " (map (e: "`${e.name}`") envs))
              ]
              [
                "Neovim profiles"
                (toString (b.length vims))
                (b.concatStringsSep ", " (map (v: "`${v.name}`") vims))
              ]
            ]
          }

          ## Reusable `./yen-modules/` vs personal `./modules/`

          Vix splits its Nix tree into two clean layers loaded together by `inputs.yen.mkFlake`:

          - **[`yen-modules/`](yen-modules/):** reusable, decoupled Yen modules and kits with zero host names or personal data.
            It covers topology, platforms, desktops, hardware, NVF features, dev shells, and harness-agnostic AI sinks.
            Composable kits include `dev-workspace`, `ai-workspace`, `ai-claude`, `ai-antigravity`, `dotfiles`, `sops-secrets`, `facter`, `github-runner`, `ci-workflow`, and `docs-site`.
          - **[`modules/`](modules/):** Vic's particularities only.
            It holds personal hosts, user profile, dotfiles, secrets, NVF profiles, personal AI skills, and assemblies composing `yen-modules/`.

          Use `yen-modules/` directly from any external Yen flake:

          ```nix
          outputs = inputs: inputs.yen.mkFlake {
            inherit inputs;
            inherit (inputs.nixpkgs) lib;
          } [ inputs.vix.yenModules ./modules ];
          # Or pick specific layers: inputs.vix.yenModuleSets.{topology,platforms,ai,kits,...}
          ```

          ## How Vix uses Yen

          Vix is organized around decoupling facts from behavior, with zero `import-tree` glue and zero string tags.

          ${d.table
            [ "Yen feature" "Where Vix uses it" ]
            [
              [
                "Kind inheritance (`extends`) & ref enums"
                "[`yen-modules/topology/machine.nix`](yen-modules/topology/machine.nix) (`place -> machine -> linux -> host/guest`, `yen.cpu.*`, `yen.desktop.*`)"
              ]
              [
                "Walled standalone homes (`wall = true`)"
                "[`yen-modules/platforms/home-manager.nix`](yen-modules/platforms/home-manager.nix) (`passUp` isolates OS sinks while sharing user capabilities)"
              ]
              [
                "Roles & tiers via Datalog selectors"
                "[`yen-modules/roles/roles.nix`](yen-modules/roles/roles.nix) and [`yen-modules/roles/user-tiers.nix`](yen-modules/roles/user-tiers.nix) (`yen.at.nearest`, `yen.at.under`, `yen.at.not`)"
              ]
              [
                "Reusable `yen.kits` & `parts` assemblies"
                "[`yen-modules/kits/`](yen-modules/kits/) and [`yen-modules/ai/workspace.nix`](yen-modules/ai/workspace.nix) composed in [`modules/flake/vix.nix`](modules/flake/vix.nix) and [`modules/vic/user.nix`](modules/vic/user.nix)"
              ]
              [
                "Harness-agnostic AI sinks"
                "[`yen-modules/ai/schema.nix`](yen-modules/ai/schema.nix) (`ai-mcp`, `ai-skills`, `ai-agents`, `ai-rules`, `ai-context`, `ai-memory` shared by Claude Code & Antigravity)"
              ]
              [
                "Pure-Nix `yen.relations` & `yen.invariants`"
                "[`yen-modules/agent/invariants.nix`](yen-modules/agent/invariants.nix) (inspired by ${d.tupu}: `secrets-need-trusted`, `runners-no-users`, `workstation-has-user`)"
              ]
              [
                "${d.cyclejs} reactive `cycle = { tree, ... }:`"
                "[`yen-modules/platforms/microvm.nix`](yen-modules/platforms/microvm.nix), [`yen-modules/topology/ssh-hosts.nix`](yen-modules/topology/ssh-hosts.nix), [`yen-modules/packages/release-images.nix`](yen-modules/packages/release-images.nix), and [`yen-modules/kits/docs-site.nix`](yen-modules/kits/docs-site.nix)"
              ]
              [
                "Stored fleet queries (`yen.queries`)"
                "[`yen-modules/agent/queries.nix`](yen-modules/agent/queries.nix) (`fleetSummary`, `freePort`, `portsOf`, `unfreeOn`, `featuresOf`)"
              ]
            ]
          }

          ## Regenerate docs and repo files

          ```sh
          # Update committed README.md and GitHub Actions workflows
          nix run .#write-files

          # Generate and build the Starlight documentation website under docs/
          nix run .#write-docs
          pnpm --dir docs build
          ```

          See the full architecture tour, live machine catalog, and invariant reference on the [Vix website](https://vic.github.io/vix/) or explore [Yen](https://yen.oeiuwq.com/).
        '';
      })
        (sortNames (tree.select allHosts))
        (sortNames (tree.select allMacs))
        (sortNames (tree.select allHomes))
        (sortNames (tree.select allEnvs))
        (sortNames (tree.select allVims));
  };
}
