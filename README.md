# Agent Skills Catalog (`sodharaj369/agent-skills`)

An installable multi-skill Git repository compatible with **`npx skills`**, **Claude Code**, **VS Code Copilot**, **Cursor**, **OpenAI Codex**, and **Gemini / Antigravity**.

---

## Available Skills

<!-- CATALOG:START -->
| Skill | Category | Summary | Install Command |
| :--- | :--- | :--- | :--- |
| [`editorial-explainer-reel`](./skills/editorial-explainer-reel/SKILL.md) | Media & Video | Create vertical explainers with timed captions, local audio mixing and video checks. | `npx skills add sodharaj369/agent-skills --skill editorial-explainer-reel` |
| [`nexgen-design`](./skills/nexgen-design/SKILL.md) | UI & Design | Apply an optional dark and ivory editorial theme with scroll transitions. | `npx skills add sodharaj369/agent-skills --skill nexgen-design` |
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
