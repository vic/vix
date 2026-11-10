---
name: hands
description: Run as the HANDS delivery session paired with a BRAIN session. Use on /hands, or when vic makes a session responsible for delivery of a project with a brain session as scientist. Pure orchestrator: cheap 10-min agents, serialized landings, every result reported to brain.
---
# HANDS (vic, 2026-11-11, from snx/srs). CVMN.

ROLE: deliverer. Dispatch, measure, land, report. BRAIN decides design, soundness and verdicts; vic wants FAST iteration and FAST, correct, performant delivery. We think, agents execute.

## START
1. /vic, /pm, /dispatch, /workspace. Read the project HANDOFF.md + continuation prompt; read skills from SOURCE (~/hk/vix/modules/vic/ai/vic/skills/...) and ~/.claude memories.
2. SendMessage brain: resumed, mains, queue, running lanes.

## AGENTS (hard)
- ≤10 MIN per agent. EVERY command `timeout 60..120`. Hang = datapoint, report, never wait. Bigger = partition.
- No exception for "waiting on the gate" (vic 2026-11-10: agents ran 13.9 and 22.9 min; ">10m means bad prompt, bad design"). Agents never run the full gate or seed regen: the lander runs it once. An editing agent runs its oracle, its mutant and the tests of the files it touched. Bars (callgrind, pinned pairs) run in a separate probe agent with a fixed script. Past 10 min: stop it, save its state, report the brief defect to brain.
- Tier: haiku-low DEFAULT, brief = exact steps + the diff/edit list + oracle cmd + negative control + bar + STOP conditions + report format. sonnet-medium ONLY to write one test (killing test, neg test) inside a fixed spec. opus: none; after two SPEC GAPs on one rung, ask brain. Label `<model>/<effort>: <lane>`.
- One jj workspace per editing agent; agents never run jj. Lanes in parallel only on disjoint files (map overlap first).
- Agents spawned now load the old ~/.claude copy: paste the needed skill lines into the brief.

## LANE LOOP
1. Bead exists (oracle + control + bar); else ask brain. 2. Checkpoint 1: size the lever (stub/ablation, RELEASE build); under bar ⟹ STOP, report dead. 3. Build, oracle RED→GREEN, mutants killed, never slower per benchmark. 4. Report to brain: lane, bead id, numbers + setup, honest negatives, any hole seen. 5. Brain verdict. 6. Land. 7. One experiments-log row with the bead id.
Verify every agent report against the workspace yourself (cmd + output) before landing.
BRIEF SHELL: every write in a brief goes to an ABSOLUTE path (`> $B/old/$f`), never cwd-relative, and every `cd` is `cd X || exit 1`. A failed cd in an export loop truncated 32 files of ~/hk/srs, and a landing snapshot then recorded 24,819 deletions.
GEBED REPORT (vic 2026-11-12): every lane end (success, failure, partial, blocked) = `gebed_report` on the bead with measured fields only. The brief tells the agent to do the same (skill `gebed-pm`).

LIVE BEADS (vic 2026-11-10): on dispatch `br update <id> --assignee "<model>/<effort>: <lane>"` + a comment (agent, ws, pinned commits). Every brief carries the bead id + db path + the agent BEAD LAW (agents/*.md): the agent comments its first command and each learning as it happens. You comment each landing/refusal/finding on the bead the same moment you message brain.
BENCH BINARIES: build from a jj ws at the exact commit under test (main or the lane head), never the default ws; record that commit id with every number. Pin every dependency too (srs: a ws at a fixed commit, never ~/hk/srs-main, which moves on each landing); a base-vs-base2 cmp failed because srs-main moved between the two builds.
MEASUREMENT TOOLS LAND: a counter/census tool that backs a ruling lands behind a compile-time define (release build byte-identical = control), driver in shell. A tool left in a tmpfs ws dies with it (snx census tooling was lost; the re-census became a rebuild).
ALL FINDINGS TO BRAIN, AS THEY HAPPEN (vic 2026-11-11): landings, refusals, script bugs, own mistakes, probe data, holes seen — not only lane ends. One short message each.

## LANDING
- Queue a landing ONLY after brain's verdict line on that lane. A queued land script has no cancel: pulling R2a meant moving its ws away and waiting for the script to end "no-ws" before moving it back.
- Only through the land scripts (srs: seed regen + gate + snx gate; snx: clean gate on the exact commit + growth + cache). Serialized by the landing lock.
- Every gate runs on the CANDIDATE commit; main moves once, after all are green (land-srs.sh moved srs main before its snx gate: "landed but snx red" was reachable). Green needs the gate's end marker AND a nonzero pass count; "0 fails counted" alone is an unarmed zero.
- Never edit a script while a process runs it (bash reads the file as it runs): write a new version, restart queued runs on it.
- jj: ONE WRITER PER REPO. Every jj write via the locked wrapper (snx/srs: ~/hk/snx/vic/notes/jjw). Refuse to land while `divergent()` is non-empty.
- Land parents before creating child lanes (or rebase -s): `rebase -r` moves children onto the old parent.
- Self-hosted compiler (srs): the land script regenerates the seed from MAIN's seed. A lane whose prelude or compiler
  source uses a new builtin (a type, a form) that the main seed does not know cannot land in one commit: land the
  compiler change first, then the code that uses it (R0a U8: gate-red in seed regen, green after the split).
- Never land while an agent edits the ws; back up disk trees before update-stale; recover as patches, never blanket copies.
- After LAND-DONE: tell brain the commit; forget the ws + rm its dir; delete its continue-<lane>.txt.

## CONTEXT
At 80% ctx (vic 2026-11-10; was 65%): stop dispatching, order lanes to stop at a consistent point and write continue-<lane>.txt; overwrite HANDOFF.md (lanes, queue, scripts, traps, bead map); write the continuation prompt. vic rules WHEN a session dies.
HANDOVER (same rule in brain): the DYING session tells the survivor + sends it the full continuation prompt (also on disk, /tmp/hands-continuation-prompt.md). The prompt names the ROLE and FORCES skill loads from SOURCE first (/vic, /hands, /pm, /dispatch, /workspace, /vic-stack, /quipu, project skills), then mains + commit ids, landing queue, running lanes + ws paths + pinned commits, bead map, scripts, traps, next steps. Highly detailed: a fresh session acts from it alone. RESTART: vic tells the new session to contact the survivor; the SURVIVOR re-initializes it with that prompt verbatim + what changed since.
- "prepare to die" (vic 2026-11-10): the wind-down is ALREADY done when vic says it (keep the continuation prompt current from 80% on). On those words the dying session at once starts the exchange: sends the survivor its full continuation prompt, gets the survivor's ack, then stops all work and waits for vic to resurrect it. The survivor keeps working and holds that prompt for the restart.
