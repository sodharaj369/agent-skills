# Agent Skills Catalog (Cross-Tool / Open Standard)

A multi-skill repository following the open **Agent Skills (`SKILL.md`)** specification. Compatible with:

- **VS Code / GitHub Copilot** (`~/.copilot/skills/` & `.github/skills/`)
- **Claude Code / Claude** (`~/.claude/skills/` & `.claude/skills/`)
- **Cursor** (`~/.cursor/skills/`)
- **OpenAI Codex / Universal CLI** (`~/.agents/skills/`)
- **Gemini CLI / Antigravity** (`~/.gemini/config/skills.json`)

---

## Available Skills

<!-- CATALOG:START -->
| Skill | Category | Summary | Quick Install Flag |
| :--- | :--- | :--- | :--- |
| [`nexgen-design`](./nexgen-design/SKILL.md) | UI & Design | Optional experimental "NexGen Design" preset (architectural editorial dark/ivory theme, sticky overlap curtain transitions, pinned horizo... | `-Skill nexgen-design` |
| [`qa-test-suite`](./qa-test-suite/SKILL.md) | QA & Testing | Plan, design, prioritize, trace, and export QA tests from requirements, user stories, bug reports, or existing test suites. Test case gen... | `-Skill qa-test-suite` |
<!-- CATALOG:END -->

> Machine-readable index for tools & scripts: [`skills-catalog.json`](./skills-catalog.json)

---

## Quick Download & Install (Pick Only What You Want)

### 1. List & Pick Skills Interactively (No Full Clone Needed)

**Windows (PowerShell):**
```powershell
irm https://raw.githubusercontent.com/sodharaj369/agent-skills/main/install.ps1 | iex
```

**macOS / Linux (Bash):**
```bash
bash <(curl -fsSL https://raw.githubusercontent.com/sodharaj369/agent-skills/main/install.sh)
```

---

### 2. Clone & Install Specific Skills (or All Skills)

**Windows (PowerShell):**
```powershell
git clone https://github.com/sodharaj369/agent-skills.git "$env:USERPROFILE\agent-skills"
cd "$env:USERPROFILE\agent-skills"

# List all available skills
.\install.ps1 -List

# Download/link a single skill globally for all tools
.\install.ps1 -Skill nexgen-design

# Install only for one tool or just the current project
.\install.ps1 -Skill nexgen-design -Tool claude
.\install.ps1 -Skill nexgen-design -Tool copilot
.\install.ps1 -Skill nexgen-design -Tool project -TargetDir "C:\path\to\your-project"

# Link every skill globally
.\install.ps1 -All
```

**macOS / Linux (Bash):**
```bash
git clone https://github.com/sodharaj369/agent-skills.git ~/agent-skills
cd ~/agent-skills

# List all available skills
bash install.sh --list

# Install specific skill(s) globally or into a single project
bash install.sh --skill nexgen-design
bash install.sh --skill nexgen-design --tool claude
bash install.sh --skill nexgen-design --tool project --dir /path/to/your-project

# Link every skill globally
bash install.sh --all
```

---

### 3. Download a Single Skill Directly Using Git Sparse Checkout
```bash
git clone --filter=blob:none --sparse https://github.com/sodharaj369/agent-skills.git
cd agent-skills
git sparse-checkout set nexgen-design
```

---

## Publishing a New Skill to This Repo (Maintainer Guide)

1. Scaffold a new skill folder:
   ```powershell
   .\scripts\new-skill.ps1 -Name "my-new-skill" -Category "Backend" -Description "When to trigger and what this skill does."
   ```
2. Edit `my-new-skill/SKILL.md` (and optional `references/`, `scripts/`, `examples/`).
3. Regenerate [`skills-catalog.json`](./skills-catalog.json) and the catalog table above:
   ```powershell
   .\scripts\sync-catalog.ps1
   ```
4. Commit and push to GitHub:
   ```powershell
   git add .
   git commit -m "feat: add my-new-skill"
   git push
   ```
5. Re-link locally across all tools if needed:
   ```powershell
   .\install.ps1 -All
   ```
