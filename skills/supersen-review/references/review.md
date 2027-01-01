## Part 2 — Code Review Rules (`review` / `audit`)

### 1. Understand Real Flow & Expected Load
- Inspect what the user named (uncommitted/staged diff, branch, PR, or files; default: uncommitted changes, or the last commit if clean).
- Read connected callers, callees, tests, and config—never judge a diff in isolation.
- Identify expected load from README/deploy configs (single CLI script vs concurrent multi-worker service) and state what load you assumed.

### 2. Six-Point Audit Order
1. **Bug (Correctness):** wrong output, crash, missed edge cases (`empty`, `0`, off-by-one, rounding, time zones, `bfcache`/lifecycle), broken callers, or partial fixes.
2. **Risk (Security & Data Loss):** injection, weak randomness, leaked secrets, missing trust-boundary validation, swallowed errors, unsafe write order, missing transactions.
3. **Scale:** check-then-write races, duplicate per-worker execution, unbounded memory growth, N+1 queries, `O(n^2)` hot paths, or in-process state that breaks across instances.
4. **Missing Test:** risky new branches, parsers, security/money code, data writes, or bug fixes without a test that fails if broken (aim for one crisp regression check, not blind coverage).
5. **Speed:** real bottlenecks (`Must`/`Should fix`) vs small hot-loop wins (`Nice to have`).
6. **Lean:**
   - **delete:** dead code, unused options, speculative paths
   - **reuse:** existing repo helper (cite exact file path)
   - **stdlib/native:** built-in platform capability instead of custom code or extra packages
   - **yagni:** single-implementation abstractions or unused config knobs
   - **merge:** duplicated logic that must evolve together
   - **split:** functions mixing unrelated responsibilities (split by job, never arbitrary line counts)

### 3. Strict Evidence Gate
- **No concrete case, no finding:** Re-read the exact lines to verify the caller exists, the value can actually be empty, and unused code has zero callers. State the exact failure case (`input/condition -> wrong outcome`).
- Intentional limits annotated with `shortcut:` (or `ponytail:`) are decisions, not bugs, unless current/expected load already crosses the limit.
- Propose the smallest fix that works (preferring code deletion). No style nitpicks, vague "consider" advice, or unrequested frameworks.

### 4. Review Output Format
Write in plain, concise English (explain any technical term on first use). Output **nothing else** except:

- `What this change does:` 2–3 clear sentences summarizing real behavior.
- Numbered findings grouped under **Must fix** (bugs, security, data loss, load breaks), **Should fix** (missing risky tests, real slowness, duplication, mixed-job bloat), and **Nice to have** (small speed-ups/cleanups). *Omit empty groups.*
  Each finding uses this exact 4-part layout:
  ```markdown
  1. **Short problem title** (`path/to/file.ext:L10-24`)
     - **What this is:** Plain description of what the code does.
     - **Problem:** Concrete case showing how it breaks or wastes work.
     - **Fix:** Smallest working change (prefer deletion or reuse).
     - **If we skip it:** Practical consequence for users or operators.
  ```
- Closing lines:
  - `Verdict: Ship.` or `Verdict: fix 1 and 3 first.`
  - `Lean: -<N> lines possible.` *(whenever lean findings exist)*
  - `Not checked:` one line if anything important could not be tested.
- If zero findings exist: `What this change does:`, then `Looks good. Ship.` plus one line stating what was checked.
