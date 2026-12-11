# vix-clean oracle & negative-control test suite on the new Yen engine (zero import-tree, zero string tags).
# Run:
#   nix eval --impure --json --file tests.nix summary
let
  b = builtins;
  selfFlake = b.getFlake "path:${toString ./.}";
  yen = import selfFlake.inputs.yen;
  inherit (selfFlake.inputs.nixpkgs) lib;
  inputs = selfFlake.inputs // {
    self = ./.;
  };

  evalWith =
    extra:
    yen.eval {
      args = {
        inherit inputs lib;
      };
      modules = [
        ./yen-modules
        ./modules
      ]
      ++ extra;
    };

  r = evalWith [ ];
  with' = m: evalWith [ m ];
  msgs = q: map (e: e.error) q.errors;
  hasMsg = q: re: lib.any (m: b.match re m != null) (msgs q);
  out = r.flake;
  frodoRef = {
    __inst = {
      kind = [ "host" ];
      name = "frodo";
    };
  };

  poisonedVarda = with' (
    { yen, ... }:
    {
      yen.aspects.poison = {
        at = yen.mac.varda;
        errors = [ "poisoned varda" ];
      };
    }
  );

  portClash = with' (
    { yen, ... }:
    {
      yen.aspects.clash = {
        at = yen.aspects.vic.headless;
        ports = [
          {
            port = 8787;
            what = "clash";
          }
        ];
      };
    }
  );

  followsClash = with' (
    { yen, ... }:
    {
      yen.aspects.clash = {
        at = yen.root;
        flake-file.inputs.clash = {
          url = "github:example/clash";
          inputs.nixpkgs.follows = "no-such-input";
        };
      };
    }
  );

  sshCycle = with' {
    yen.ssh-host.loop-a.proxyJump = "loop-b";
    yen.ssh-host.loop-b.proxyJump = "vic@loop-a";
  };

  runnerClaim = with' (
    { yen, ... }:
    {
      yen.host.tom2.system = yen.system.x86_64-linux;
      yen.assemblies.ci-tom2 = yen.kits.github-runner {
        runner = {
          at = yen.host.tom2;
          settings.label = "ubuntu-latest";
        };
      };
    }
  );

  runnerWithUser = with' (
    { yen, ... }:
    {
      yen.host.tom.users = [ yen.user.vic ];
    }
  );

  workstationNoUser = with' (
    { yen, ... }:
    {
      yen.host.ghost-ws = {
        system = yen.system.x86_64-linux;
        workstation = true;
      };
    }
  );

  sharedPkgs = with' (
    { yen, ... }:
    {
      yen.host.frodo.sharedPkgs = true;
      yen.host.nargun.sharedPkgs = true;
    }
  );

  autologinBad = with' (
    { yen, ... }:
    {
      yen.host.tom.autologin = yen.user.vic;
    }
  );

  homeBlockProbe = with' (
    { yen, ... }:
    {
      yen.kinds.root.sinks.customProbe.reduce = yen.reduce.list;
      yen.aspects.home-os-and-root-probe = {
        at = yen.home.nargun;
        os.environment.variables.LEAKED_FROM_HOME = "bad";
        customProbe = "passed-open-world";
      };
    }
  );

  # Standalone external-consumer test: load ONLY `./yen-modules` (ZERO `./modules/`!)
  # with brand-new users `alice` (full dev + ai-workspace) and `bob` (standalone Antigravity without Claude Code).
  standaloneExternal = yen.eval {
    args = {
      inherit inputs lib;
    };
    modules = [
      ./yen-modules
      (
        { yen, ... }:
        {
          yen.user.alice = {
            fullName = "Alice Example";
            email = "alice@example.org";
            shell = "fish";
            admin = true;
            githubUser = "alice";
            use = [ yen.aspects.user.headless ];
          };
          yen.user.bob = {
            fullName = "Bob Example";
            email = "bob@example.org";
            shell = "fish";
            use = [
              yen.aspects.ai-mcp-codebase-memory
              yen.aspects.ai-skills-core
            ];
          };
          yen.host.demo = {
            system = yen.system.x86_64-linux;
            users = [ yen.user.alice ];
            workstation = true;
            trusted = true;
            desktops = [ yen.desktop.niri ];
          };
          yen.host.solo = {
            system = yen.system.x86_64-linux;
            users = [ yen.user.bob ];
            workstation = true;
          };
          yen.assemblies.alice-dev = yen.kits.dev-workspace {
            headless.at = yen.user.alice;
            full.at = yen.user.alice;
            gui.at = yen.aspects.user.gui;
          };
          yen.assemblies.alice-ai = yen.kits.ai-workspace {
            user.at = yen.user.alice;
          };
          yen.assemblies.bob-agy-only = yen.kits.ai-antigravity {
            user.at = yen.user.bob;
          };
          yen.aspects.shared-team-ai = {
            at = yen.kinds.user;
            ai-rules.team-style = "Keep functions small.";
            ai-context = "# Team Instructions";
            ai-memory."TEAM.md" = ./yen-modules/helpers.nix;
          };
        }
      )
    ];
  };

  aliceHm = standaloneExternal.flake.nixosConfigurations.demo.config.home-manager.users.alice;
  bobHm = standaloneExternal.flake.nixosConfigurations.solo.config.home-manager.users.bob;
  frodoVicHm = out.nixosConfigurations.frodo.config.home-manager.users.vic;

  ciRunnerActive = lib.sort lib.lessThan (
    lib.filter (id: r.active.ci-runner.${id}) (lib.attrNames r.active.ci-runner)
  );

  checks = {
    no-errors = r.ok && r.errors == [ ];
    check-ok = r.check.ok && r.check.violations == [ ];
    no-undefined = r.undefined == [ ];
    no-opaque = r.check.opaque == [ ];
    vix-broken-mac-blocks =
      lib.any (e: e.error == "poisoned varda" && e.from == "mac:varda") poisonedVarda.errors
      && poisonedVarda.flake ? invalid-flake-errors;
    labels = (r.labels.ai-vic-agents.trust or null) == 2;
    inventory-present = r ? inventory && !(r ? data) && r.inventory ? host;
    unfree-on-frodo =
      r.ask.unfreeOn { place = frodoRef; } != [ ]
      && r.ask.unfreeOn { place = "frodo"; } == r.ask.unfreeOn { place = frodoRef; };
    ports-of-frodo =
      lib.any (p: p.port == 8787 && p.what == "headroom") (r.ask.portsOf { place = frodoRef; })
      && r.ask.portsOf { place = "frodo"; } == r.ask.portsOf { place = frodoRef; };
    aspects-on-frodo = r.ask.aspectsOn { place = "frodo"; } == r.ask.aspectsOn { place = frodoRef; };
    free-port-frodo =
      ((r.ask.freePort { place = frodoRef; }).port or null) == 8000
      && ((r.ask.freePort { place = "frodo"; }).port or null) == 8000;
    query-typo-rejected =
      (r.ask.freePort { place = "fordo"; }).ok == false
      && lib.any (e: (e.code or "") == "unknown-instance") (r.ask.freePort { place = "fordo"; }).errors;
    fleet-summary-query =
      lib.length (r.ask.fleetSummary { }).hosts == 9 && lib.length (r.ask.fleetSummary { }).vims == 5;
    cli-features-of-nvim = (r.ask.featuresOf { vim = "nvim"; }).theme == "base24-rebecca";
    flake-exposes-yen-handle = out ? yen && out.yen.ok;
    port-clash-fires = hasMsg portClash ".*unique-port: clash at host:frodo:8787.*";
    follows-undeclared-fires = hasMsg followsClash ".*follows-declared:.*no-such-input.*";
    ssh-jump-cycle-fires = hasMsg sshCycle ".*proxyJump cycle.*loop-a.*loop-b.*";
    runners-no-users-fires =
      !runnerWithUser.ok
      && lib.any (v: v.invariant == "runners-no-users") runnerWithUser.check.violations;
    workstation-has-user-fires =
      !workstationNoUser.ok
      && lib.any (v: v.invariant == "workstation-has-user") workstationNoUser.check.violations;
    autologin-requires-account =
      !autologinBad.ok
      && lib.any (
        v:
        v.invariant == "aspect:autologin"
        && v.at == "host:tom"
        && (v.message or "") == "autologin user must have an account on that host (`host.users`)"
      ) autologinBad.check.violations;
    home-blocks-os-allows-root =
      homeBlockProbe.ok
      && (homeBlockProbe.reduced.customProbe.root or [ ]) == [ "passed-open-world" ]
      && !(
        (homeBlockProbe.flake.nixosConfigurations.nargun.config.environment.variables or { })
          ? LEAKED_FROM_HOME
      );
    docs-site-assertions-pass =
      (out.docsSite.assertions."site.links-resolve" or false)
      && (out.docsSite.assertions."site.tupu-cycle-linked" or false)
      && (out.docsSite.assertions."site.all-hosts-documented" or false);
    no-member-scopes =
      !(lib.any (s: s.kind == [ "_member" ] || lib.hasInfix "_member" s.id) r.scopes)
      && !(lib.any (f: lib.elem "_member" f) r.facts)
      && lib.length (lib.attrNames r.inventory.host) == 9;
    ci-runner-role =
      ciRunnerActive == [
        "host:bill"
        "host:tom"
        "mac:bert"
      ];
    nested-aspects-active =
      (r.active."vic.headless"."host:frodo/user:vic" or false)
      && (r.active."vic.gui"."host:frodo/user:vic" or false)
      && (r.active."vic.secrets"."host:frodo/user:vic" or false)
      && (standaloneExternal.active."user.headless"."host:demo/user:alice" or false)
      && (standaloneExternal.active."ai.pi"."host:demo/user:alice" or false);
    runner-claim-fires = lib.any (e: (e.code or "") == "key-conflict") runnerClaim.errors;
    shared-pkgs-follows =
      sharedPkgs.ok
      && sharedPkgs.flake.sharedPkgs.nargun.follower
      && sharedPkgs.flake.sharedPkgs.nargun.leader == "frodo"
      && !sharedPkgs.flake.sharedPkgs.frodo.follower;
    mac-primary-users =
      out.darwinConfigurations.varda.config.system.primaryUser == "vic"
      && out.darwinConfigurations.bert.config.system.primaryUser == "runner";
    frodo-hostname = out.nixosConfigurations.frodo.config.networking.hostName == "frodo";
    all-configs-present =
      lib.length (lib.attrNames out.nixosConfigurations) == 9
      && lib.length (lib.attrNames out.darwinConfigurations) == 2
      && lib.length (lib.attrNames out.homeConfigurations) == 8;
    yen-modules-exposed =
      out ? yenModules && out ? yenModuleSets && out.yenModuleSets ? ai && out.yenModuleSets ? kits;
    yen-modules-standalone-alice =
      standaloneExternal.ok
      && standaloneExternal.errors == [ ]
      && standaloneExternal.check.violations == [ ]
      && standaloneExternal.flake.nixosConfigurations.demo.config.networking.hostName == "demo"
      && aliceHm.programs.claude-code.enable
      && aliceHm.programs.claude-code.mcpServers ? codebase-memory
      && aliceHm.programs.claude-code.mcpServers ? headroom
      && aliceHm.programs.antigravity-cli.enable
      && aliceHm.programs.antigravity-cli.mcpServers ? codebase-memory
      && aliceHm.programs.antigravity-cli.mcpServers ? headroom
      && aliceHm.programs.antigravity-cli.context ? GEMINI
      && aliceHm.home.file ? ".gemini/config/rules/team-style.md"
      && aliceHm.home.file ? ".gemini/TEAM.md"
      && aliceHm.home.file ? ".claude/TEAM.md";
    yen-modules-antigravity-standalone-bob =
      !bobHm.programs.claude-code.enable
      && bobHm.programs.antigravity-cli.enable
      && bobHm.programs.antigravity-cli.mcpServers ? codebase-memory
      && bobHm.programs.antigravity-cli.skills ? rtk
      && bobHm.home.file ? ".gemini/config/rules/team-style.md"
      && bobHm.home.file ? ".gemini/TEAM.md";
    frodo-ai-shared-sinks =
      frodoVicHm.programs.claude-code.mcpServers ? deepwiki
      && frodoVicHm.programs.antigravity-cli.mcpServers ? deepwiki
      && frodoVicHm.programs.claude-code.skills ? vic
      && frodoVicHm.programs.antigravity-cli.skills ? vic
      && frodoVicHm.home.file ? ".claude/RTK.md"
      && frodoVicHm.home.file ? ".gemini/RTK.md";
  };

  failed = lib.filter (n: !checks.${n}) (lib.attrNames checks);
  total = lib.length (lib.attrNames checks);
in
{
  inherit checks failed out;
  summary = {
    ok = failed == [ ];
    inherit total failed;
    passed = total - lib.length failed;
  };
}
