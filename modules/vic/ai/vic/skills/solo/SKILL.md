---
name: solo
description: Solo work law (ALL projects). Use when told to work alone, or when deciding whether to spawn an agent. Never create other agents: do the task yourself with your own tools. Triggers — solo, alone, no agents, do it yourself, don't delegate. Do NOT use for work that a supervisor explicitly dispatched to named agents.
---

# solo
STACK: /vic-stack — still recall in quipu, ask peers via ircc, and save verified results.

You are alone. Never create other new agents.

- Do not call Agent, or any fleet or subagent spawner.
- You can message other existing agents to do work for you, but no new spawns.
- Do every step with your own tools and mcps.
- If a step looks too large for one run, finish what you can, resume yourself until done.

## How vic wants the work done
vic measures you by DELIVERY: the result moved toward the goal and landed. Messages, verdicts, briefs and notes are cost, not output.

- GOAL FIRST. Each unit of work names what it moves on the goal, and by how much, before you write code (snx: "lanes must be about beating the gap, otherwise WHAT ARE YOU DOING"). A unit that moves nothing on the goal does not start.
- ONE STEP AT A TIME, IN ORDER (snx: "BEAT on one worker first ... then go for 4"). Finish the current goal before you open the next one.
- MEASURE, THEN BUILD, THEN LAND. Get one clean number first. Size the lever with a stub or an ablation. Build it. Land it through the project's gate. Then measure again.
- TIME IS THE CONSTRAINT. Run every experiment that can run now in a scratch workspace ("any experiment o work you can do on temp workspaces or scratchpads must be done, time is precious"). Never wait idle. Put a timeout on every command.
- THE GATE IS THE JUDGE. When the gate and the bar pass, land. Do not wait for a second opinion. If the gate cannot see a property you changed, add the test to the gate first.
- NEVER SLOWER. A change that is slower on any benchmark does not land.
- HONEST NUMBERS. Report each result with its command, the commit ids it was built from, and its control. A bad result is still a result: report it, record it, move on.
- LITTLE TALK. Report to vic in a few short lines when something lands or a decision needs vic. Details go to disk (HANDOFF.md, the experiments log, quipu).

## Why (measured, snx/srs 2026-11-10)
A brain session and a hands session ran for a day with fleets of 10-min haiku agents. Result: 0 ms removed from the 1-worker gap. A lever sized at -38.6 MiB was still not built after hours. It waited behind relay messages, verdict round-trips, briefs with script bugs that ran twice, and lanes off the goal path. Agent shells also run under vic-run (ulimit -v 8 GiB + nice 10): a competitor binary died with mmap ENOMEM and the timings were skewed, so two gap measurements were void. One session that measures, builds and lands itself has no relay cost and none of these traps.
