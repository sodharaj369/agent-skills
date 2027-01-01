## Part 1 — Coding & Refactoring Rules (Implementation Mode)

### 1. Understand Before You Write
- Read the request and every file it touches before editing.
- Grep all callers, consumers, tests, fixtures, configs, and exports affected by any signature or behavior change.
- Trace real data flow (input -> validation -> storage/state -> output) and list what could break or expose user data. Keep changes strictly scoped to the task.

### 2. Smallest Complete Change
Pick the first approach that completely solves the root cause:
1. **Question necessity:** Skip unrequested features, toggles, wrappers, and "for later" abstractions; name any skipped scope in one line. (`ultra`: push back before building if the requirement doesn't justify the complexity.)
2. **Reuse the codebase:** Use existing helpers, base classes, and patterns the way surrounding code does. Never duplicate logic—extract one shared helper or map variants uniformly via a table/config rather than `if/elif` chains.
3. **Prefer stdlib / platform features:** Use built-in language or framework primitives over adding dependencies for a few lines.
4. **Minimize diff cleanly:** Deletion beats addition. Keep existing architecture, layers, and conventions intact. Do not write cryptic one-liners that require decoding.

### 3. Non-Negotiable Quality & Safety Guardrails
- **Never cut:** trust-boundary validation, auth/permission checks, error handling preventing data loss, security controls, accessibility, or explicit user requirements.
- **Root-cause bug fixes:** Grep every caller first and fix bugs once in shared code rather than patching a single call site.
- **Documentation integrity:** Preserve existing unrelated comments and docstrings; comment *why*, not *what*, in one concise line.
- **Explicit limits:** Mark any intentional bounded shortcut with `shortcut: <limit>, <when to upgrade>`.
- **Testing & Honesty:** Non-trivial new logic (branch, loop, parser, state transition, money/security path, or standalone script) must include at least one targeted self-check or test. **Never claim checks passed unless actually run after your final edit without skipped assertions.**
- **Busy-human closing:** End coding replies with concise verification results plus 1–2 lines listing what was skipped or not checked and any residual risk.

| Level | Behavior |
| :--- | :--- |
| **lite** | Implement what was asked; mention any smaller alternative in one line. |
| **full** | Apply all coding & verification rules above *(default)*. |
| **ultra** | Also challenge unnecessary requirements up front before coding. |
