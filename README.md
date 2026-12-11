# vix

Vic's real-world Nix fleet built with [Yen](https://yen.oeiuwq.com/).
One tree of plain Nix modules drives 9 NixOS hosts, 2 Macs, 2 standalone homes, 6 dev shells, and 5 Neovim profiles.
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

| Category | Count | Instances |
| --- | --- | --- |
| NixOS hosts | 9 | `annatar`, `bill`, `bombadil`, `frodo`, `mordor`, `nargun`, `nienna`, `smaug`, `tom` |
| macOS machines | 2 | `bert`, `varda` |
| Standalone homes | 2 | `bitstream`, `nargun` |
| Dev environments | 6 | `fullenv`, `goenv`, `nixenv`, `nodeenv`, `pyenv`, `rustenv` |
| Neovim profiles | 5 | `astrovim`, `lazyvim`, `neovim`, `nvim`, `vscode-vim` |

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

| Yen feature | Where Vix uses it |
| --- | --- |
| Kind inheritance (`extends`) & ref enums | [`yen-modules/topology/machine.nix`](yen-modules/topology/machine.nix) (`place -> machine -> linux -> host/guest`, `yen.cpu.*`, `yen.desktop.*`) |
| Isolated standalone homes (`yen.cycle.block`) | [`yen-modules/platforms/home-manager.nix`](yen-modules/platforms/home-manager.nix) (`intercept` blocks OS sinks while sharing user capabilities open-world) |
| Roles & tiers via Datalog selectors | [`yen-modules/roles/roles.nix`](yen-modules/roles/roles.nix) and [`yen-modules/roles/user-tiers.nix`](yen-modules/roles/user-tiers.nix) (`yen.at.nearest`, `yen.at.under`, `yen.at.not`) |
| Reusable `yen.kits` & `parts` assemblies | [`yen-modules/kits/`](yen-modules/kits/) and [`yen-modules/ai/workspace.nix`](yen-modules/ai/workspace.nix) composed in [`modules/flake/vix.nix`](modules/flake/vix.nix) and [`modules/vic/user.nix`](modules/vic/user.nix) |
| Harness-agnostic AI sinks | [`yen-modules/ai/schema.nix`](yen-modules/ai/schema.nix) (`ai-mcp`, `ai-skills`, `ai-agents`, `ai-rules`, `ai-context`, `ai-memory` shared by Claude Code & Antigravity) |
| Pure-Nix `yen.relations` & `yen.invariants` | [`yen-modules/agent/invariants.nix`](yen-modules/agent/invariants.nix) (inspired by [Tupu](https://github.com/vic/tupu): `secrets-need-trusted`, `runners-no-users`, `workstation-has-user`) |
| [Cycle.js](https://cycle.js.org) reactive `cycle = { tree, ... }:` | [`yen-modules/platforms/microvm.nix`](yen-modules/platforms/microvm.nix), [`yen-modules/topology/ssh-hosts.nix`](yen-modules/topology/ssh-hosts.nix), [`yen-modules/packages/release-images.nix`](yen-modules/packages/release-images.nix), and [`yen-modules/kits/docs-site.nix`](yen-modules/kits/docs-site.nix) |
| Stored fleet queries (`yen.queries`) | [`yen-modules/agent/queries.nix`](yen-modules/agent/queries.nix) (`fleetSummary`, `freePort`, `portsOf`, `unfreeOn`, `featuresOf`) |

## Regenerate docs and repo files

```sh
# Update committed README.md and GitHub Actions workflows
nix run .#write-files

# Generate and build the Starlight documentation website under docs/
nix run .#write-docs
pnpm --dir docs build
```

See the full architecture tour, live machine catalog, and invariant reference on the [Vix website](https://vic.github.io/vix/) or explore [Yen](https://yen.oeiuwq.com/).
