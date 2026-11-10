---
name: compiler-craft
description: Compiler engineering lessons (ANY language project) taken from reading other compilers and from our own compiler work. Use before designing or ruling on a front end, type checker, analysis, IR, cache, allocator, backend, bootstrap or a compile-speed / memory bar. Triggers — compiler, typer, interning, dependent types, bounds proof, Datalog analysis, region, arena, self-host, seed, fixpoint, incremental, compile speed, page faults.
---

# COMPILER CRAFT (vic, global) CVMN. Each line = a technique + where it was seen. Read the cited file before you copy the idea: a header doc is a claim, a number there is theirs.

STACK: /vic-stack (recall first) · /oracle · /probes. "X does it" is never the reason: the measured gain on OUR workload is.

## 1. DATA SHAPE (speed + memory come from here first)
- ONE intern pool for types AND values, u32 ids; "all interned objects have both a value and a type" (zig src/InternPool.zig:1-2). Equality = id equality. A value used inside a type (a length, an index bound) is interned by NORMAL FORM in the same pool, so the unifier needs no extra compare.
- Thread id encoded in the id + per-thread local lists + shards: threads intern without a global lock (zig src/InternPool.zig:23-36).
- Flat arrays of small ids (structure of arrays), never pointer trees: AST / tokens / types as u8+u32 columns. Indices survive region moves and halve pointer bytes.
- Staged IRs with a hard wall: untyped IR per FILE, typed IR per FUNCTION; after lowering NO access back to AST, tokens or source bytes except to print an error (zig lib/std/zig/Zir.zig header; src/Air.zig header). A late AST read = a hidden dependency + cache misses.
- Persistent path-copy maps as the only table = the classic functional-compiler sin: bytes per insert ~ node words x depth, dead versions stay in the arena. Unique flat tables mutated in place; share by index.
- A scan of "all ids" inside a per-item loop is quadratic the day the id count grows. Index by owner once.

## 2. TYPES THAT CARRY PROOFS (errors impossible at run time)
- A size in a type (Str(5), Array[A](n), Str(n + 1)) is a TYPE: with it, an out-of-bounds access is not expressible. Proof at compile time or reject. Never an "interim" run-time check, trap or sentinel: that is the unsafe path under another name.
- The line between proof and check, stated well by zed (README "Ranges and refinements"): a range IN A TYPE must be proved or the build fails; the check the author writes himself returns a failure VALUE (Option); an attribute can forbid even that.
- Decidable arithmetic only: linear forms over immutable binders, "a small set of procedures that always finish", no SMT (zed README "Ranges and refinements"). Two terms with different normal forms are different: print both, never "probably equal".
- A proven index is a value of a proof type: it MOVES (param, field, return) and is never re-proved. Re-checking a proven index cost a measured +14 M instructions elsewhere (koru concepts/frag-a-field-typed-by-a-grid-name-is-a-certified-index.md: "the name IS the proof").
- Facts are flow-sensitive: a definition of a variable ends every fact that mentions it. Loop counters: assume the range, run the pass on a copy, keep it only if every back edge stays inside (induction), bounded rounds (relax libs/relax/codegen/src/ranges.rs header). More fact sources: masks, remainders, constants.
- The proof crosses a call in the SIGNATURE (callee states it, caller proves once). No interprocedural solve on the hot path.
- An `else <default>` added to satisfy a checker is a sentinel. Return the Option.

## 3. ANALYSES AS RULES (Datalog-style)
- Measure rows before speed: per-program-point closure (classic liveness) can be 45% of all rows for one consumer. Structured control flow lets you answer "is there a later use" from interval labels on same-variable use pairs: tens of times fewer rows, same verdicts.
- Cost is per join candidate, not per derived row. A reference engine (Souffle) on your own facts gives the floor in an hour; if the floor is near you, the rules are the wall, not the engine.
- Many small solves: per-solve fixed cost dominates. Compile the rule plan ONCE; seed a rule group by its trigger so a def without the feature pays ~0; batch with the unit id as the leading join column when setup still dominates.
- Rule plans written as numbered columns = a wrong column compiles. Keep the rule TEXT beside the plan and diff engine vs reference engine on every land until a plan compiler exists.
- Filter atoms (comparisons) have no index: watch pairs x candidates (k^3 shapes) with a scaling test (n vs 8n).
- Tabled CFG analyses were cubic in another project; use labels or a functional pass where structure gives the answer.

## 4. MEMORY
- No annotations is possible: the compiler places every allocation and free; free at the static last use; in-place update of an unshared value; cyclic data only in arenas or id-indexed graphs (zed README "Memory").
- Region inference (destination passing = region polymorphism) is SOUND without annotations; its weakness is precision on path-copy code, where old and new nodes share one type and one region. Measure it on in-place code, not on persistent code.
- A capability's mint..discharge is a liveness interval known at compile time; nested intervals pack optimally in one linear pass and peak memory becomes a stated number (koru concepts/frag-an-obligation-is-a-liveness-interval.md; unbuilt there: an idea).
- An AMBIENT "current region" global is what makes later freeing need copy-out. Every allocating node carries its region operand from day 1, even while all of them point at one arena.
- Arenas by lifetime class: a burst arena per compile whose emptied chunks go straight back, a kept arena, thread-owned chunks with a lock-free remote free list (relax libs/relax/base/src/zone_alloc.rs header).
- Workers keep their chunks between tasks: a fresh 2 MB chunk per scoped thread measured 1.6 GB committed for 192 MB live and 571k faults (relax libs/relax/base/src/pool.rs header).
- Page faults follow peak bytes. A block under 2 MiB can never be one huge page; many equal big blocks = per-phase tables: size or reuse them before any madvise.
- Built-in accounting by subsystem tag, one load when off, split at the moment of the peak (relax libs/relax/base/src/memstat.rs header). Build it once; stop writing ad-hoc probes.
- First-touch fault attribution is not a cause; rank by live bytes at the peak.

## 5. BUILD SPEED + CACHES
- Cache key = content hashes of every input (compiler build, config, the unit's body, the INTERFACE fingerprints of what it can depend on); never timestamps; refer to others by stable identity, not this run's numbers (relax libs/relax/compiler/src/cache.rs header).
- Symbol names from content or declared name, never a run counter: one edited function must change ~one unit.
- When C is the backend, the C compiler is the wall (measured 96% of a build). Emit explicit C types (no __auto_type) so a fast C compiler works; per-unit chunks so grouping is packaging; a dev path through the fast compiler, release through the optimizer.
- Splitting translation units loses cross-unit inlining (measured +12% instructions): a release decision, measured.
- Deep recursion in the compiler: continue on a fresh stack segment near the red zone (relax libs/relax/base/src/stack.rs header) or use an explicit stack. Stack overflow is a memory error.
- "Faster than X" needs X measured on this host: wall source -> binary, cold and warm, lines per second, commands and versions recorded.

## 6. BOOTSTRAP + INDEPENDENCE
- Fixpoint (compiler output == its own rebuild's output) proves reproducibility, not correctness: the self-built compiler must also pass the behaviour tests.
- The old compiler's output is never the new one's oracle: the new one is supposed to differ. Oracles = own seed fixpoint + program outputs + reference-engine diffs.
- If the old compiler is the only checker of the new one's source, the new one is not independent, whatever the fixpoint says.
- Deferring the type core until after self-host makes it a retrofit over a compiler written in the old style. Put the core guarantees in before, or on, the bootstrap path.
- Independence gate: a copy of the tree with the old system deleted must build from the seed and pass everything. Prove the gate can FAIL first. Add a file-open trace (zero old paths) because a guard at the top of a script hides swallowed reads. Mutant: put one old read back.
- Seed update only inside the branch where the fixpoint holds; a test keeps seed == current emit.
- A subset gate written as a regex misses cases; the law is a check with a named diagnostic, and no output is printed after any diagnostic.

## 7. METHOD SEEN IN OTHER COMPILER REPOS
- KNOWN_GAPS file: every open gap with a minimal repro and what the reference does; the entry is deleted in the change that fixes it (relax libs/relax/KNOWN_GAPS.md).
- "Don't special-case a test or add a heuristic that only makes one test pass"; the reference implementation is always right, port the rule (relax libs/relax/CONTRIBUTING.md).
- No thresholds or fuel whose crossing changes the answer; termination from a lattice of finite height (zed docs/thresholds.md:3-8).
- Scaling oracle: n vs 8n may cost at most ~24x; n^2 needs a recorded reason (zed COMPLEXITY.md).
- Acceptance never depends on optimizer strength, tree shaking or a flag. No flag turns checks off.
- Outcomes as named branches the caller must handle; a discarded payload is named explicitly (koru blog "errors as values").
- "A check that cannot match reports clean": show the check firing before trusting its silence (koru concepts/frag-a-check-that-cannot-match-reports-clean.md).

## 8. BARS
- "Never slower" compares correct with correct: a baseline from a build that skips a required check is not a bar. Record old and new, the new one is the baseline.
- Pay per use: a new check costs ~0 on code that does not use the feature; report per class (uses / does not use), not one total.
- An estimate must follow the data: a change in one phase (more type ids) can land its cost in another (a scan in the emitter). Size on the whole pipeline.
- A stub that removes a callee bounds the callee body, not the call overhead: size by call/piece count.
