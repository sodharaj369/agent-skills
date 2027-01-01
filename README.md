# Agent Skills Catalog (`sodharaj369/agent-skills`)

[![CI](https://github.com/sodharaj369/agent-skills/actions/workflows/ci.yml/badge.svg)](https://github.com/sodharaj369/agent-skills/actions/workflows/ci.yml) · [Release notes](CHANGELOG.md) · [Version](VERSION)

Install individual skills for QA, code review, design and video production. Each skill includes its own instructions and any supporting files. Keep the whole skill folder together.

## Quick start

```bash
npx skills add sodharaj369/agent-skills --skill qa-test-suite
```

Try the [payment retry exercise](skills/qa-test-suite/examples/payment-retry.md) and compare the results with the [expected CSV](skills/qa-test-suite/examples/payment-retry.csv).

---

## Walk through a checkout release

Each QA skill works independently. To use them together, pass the previous report and the new evidence to the next skill. Keep requirement IDs and build identifiers intact.

| Stage | Example prompt | Sample output |
| --- | --- | --- |
| Review | Which retry rules are testable and which need a product decision? | [PAY-01 to PAY-03](skills/qa-requirement-review/examples/payment-retry.md) |
| Design | Generate cases for the confirmed retry and distinct-order rules. | [Three test cases](skills/qa-test-suite/examples/payment-retry.csv) |
| Investigate | Trace two debits for one order and identify the next check. | [BUG-7 evidence](skills/qa-bug-investigator/examples/payment-retry.md) |
| Decide | Assess rc3 against the release gates using the supplied run results. | [Release recommendation](skills/qa-release-readiness/examples/payment-retry.md) |

The scenario is synthetic. Supply actual execution results for a real release decision. The generated test suite alone cannot establish a pass.

## Available Skills

<!-- CATALOG:START -->
| Skill | Category | Summary | Install Command |
| :--- | :--- | :--- | :--- |
| [`editorial-explainer-reel`](./skills/editorial-explainer-reel/SKILL.md) | Media & Video | Create vertical explainers with timed captions, local audio mixing and video checks. | `npx skills add sodharaj369/agent-skills --skill editorial-explainer-reel` |
| [`nexgen-design`](./skills/nexgen-design/SKILL.md) | UI & Design | Apply an optional dark and ivory editorial theme with scroll transitions. | `npx skills add sodharaj369/agent-skills --skill nexgen-design` |
| [`qa-bug-investigator`](./skills/qa-bug-investigator/SKILL.md) | QA & Testing | Investigate defects using reproduction steps, API traces, logs and database evidence. | `npx skills add sodharaj369/agent-skills --skill qa-bug-investigator` |
| [`qa-release-readiness`](./skills/qa-release-readiness/SKILL.md) | QA & Testing | Assess release evidence, identify blockers and recommend GO, NO-GO or HOLD. | `npx skills add sodharaj369/agent-skills --skill qa-release-readiness` |
| [`qa-requirement-review`](./skills/qa-requirement-review/SKILL.md) | QA & Testing | Find ambiguous requirements and turn confirmed rules into testable acceptance criteria. | `npx skills add sodharaj369/agent-skills --skill qa-requirement-review` |
| [`qa-test-suite`](./skills/qa-test-suite/SKILL.md) | QA & Testing | Turn requirements into prioritized test cases, trace coverage and validate BrowserStack CSV exports. | `npx skills add sodharaj369/agent-skills --skill qa-test-suite` |
| [`reel-editing-pipeline`](./skills/reel-editing-pipeline/SKILL.md) | Media & Video | Edit raw footage into short videos with captions, voiceover and previews. | `npx skills add sodharaj369/agent-skills --skill reel-editing-pipeline` |
| [`supersen-review`](./skills/supersen-review/SKILL.md) | Engineering & Review | Review code changes, trace callers and rank findings by severity. | `npx skills add sodharaj369/agent-skills --skill supersen-review` |
<!-- CATALOG:END -->

> Machine-readable index: [`skills-catalog.json`](./skills-catalog.json)

---

## Try the QA skill

After installing `qa-test-suite`, ask your agent:

> A payment succeeds, but the customer sees a timeout. Retrying the same order must produce only one debit. Generate regression cases using our project template.

Example case for this requirement:

| Priority | Action | Expected result |
| --- | --- | --- |
| High | Simulate a timeout after a successful debit, retry the same order, then check its transactions. | Exactly one debit exists for the order. |

To check a bundled 30-column export from the repository root, run `python3 skills/qa-test-suite/scripts/validate_csv.py cases.csv`. This checks headers, field counts, titles and priorities. Review coverage and expected outcomes separately.

## Install Skills Directly From Git

### Option 1: One-Command Install via Open `skills` CLI (Recommended)
```bash
# List all available skills in this repository
npx skills add sodharaj369/agent-skills --list

# Install a specific skill into your project
npx skills add sodharaj369/agent-skills --skill supersen-review
npx skills add sodharaj369/agent-skills --skill nexgen-design

# Install all skills globally across detected coding agents
npx skills add sodharaj369/agent-skills --all -g
```

---

### Option 2: Zero-Node Interactive Selector (`install.ps1` / `install.sh`)

**Windows (PowerShell):**
```powershell
irm https://raw.githubusercontent.com/sodharaj369/agent-skills/main/install.ps1 | iex
```

**macOS / Linux (Bash):**
```bash
bash <(curl -fsSL https://raw.githubusercontent.com/sodharaj369/agent-skills/main/install.sh)
```

Or clone and install selectively by tool or project:
```powershell
git clone https://github.com/sodharaj369/agent-skills.git "$env:USERPROFILE\agent-skills"
cd "$env:USERPROFILE\agent-skills"

.\install.ps1 -List
.\install.ps1 -Skill supersen-review -Tool claude
.\install.ps1 -Skill nexgen-design -Tool project -TargetDir "C:\path\to\your-project"
.\install.ps1 -All
```

---

### Option 3: Git Sparse Checkout (Single Skill Folder Only)
```bash
git clone --filter=blob:none --sparse https://github.com/sodharaj369/agent-skills.git
cd agent-skills
git sparse-checkout set skills/supersen-review
```

---

## Installation and updates

From a full checkout, use Bash with Python 3 on Linux or PowerShell on Windows. These commands copy one skill to the current project's `.agents/skills`, `.claude/skills` and `.github/skills` folders.

```bash
bash install.sh --skill qa-test-suite --tool project --dir .
```

```powershell
.\install.ps1 -Skill qa-test-suite -Tool project -TargetDir .
```

To update a copy, save local edits first, pull the latest changes and rerun the same command. A successful reinstall replaces that skill directory. For a single skill checkout, copy the complete directory manually. Global installs from a local checkout link to the source and require it to stay in place.

## Verify a change

Run `python -B -m unittest discover -s tests -v` from the repository root. CI runs the native project installer on Ubuntu and Windows in temporary directories. This checks packaging and CSV structure. Review generated cases against their source requirements separately.

For a release, update [VERSION](VERSION) using major.minor.patch, add a matching [changelog](CHANGELOG.md) entry and regenerate the catalog with the command below.

## Publishing New Skills to This Repo (Maintainer Guide)

1. Scaffold a new skill under `skills/`:
   ```powershell
   .\scripts\new-skill.ps1 -Name "my-next-skill" -Category "Backend" -Description "When to trigger and what this skill does."
   ```
2. Edit `skills/my-next-skill/SKILL.md` (and optional `references/`, `scripts/`, `examples/`).
3. Regenerate [`skills-catalog.json`](./skills-catalog.json) and the catalog table above:
   ```powershell
   .\scripts\sync-catalog.ps1
   ```
4. Commit and push to GitHub:
   ```powershell
   git add .
   git commit -m "feat: add my-next-skill"
   git push origin main
   ```
5. Re-link locally across Claude Code, VS Code Copilot, Cursor, and `.agents`:
   ```powershell
   .\install.ps1 -All
   ```
