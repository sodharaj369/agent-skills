# Shared Agent Skills (Cross-Tool / Open Standard)

Vendor-neutral AI coding agent skills following the open **Agent Skills (`SKILL.md`)** specification. Works identically across:

- **VS Code / GitHub Copilot** (`~/.copilot/skills/` & `~/.agents/skills/`)
- **Claude Code / Claude** (`~/.claude/skills/`)
- **Cursor** (`~/.cursor/skills/` & `~/.agents/skills/`)
- **OpenAI Codex / Universal CLI** (`~/.agents/skills/`)
- **Gemini / Antigravity** (`~/.gemini/config/skills.json`)

## Included Skills
- `nexgen-design/` — Architectural editorial dark/ivory theme, sticky overlap curtains, pinned horizontal card tracks, twin split-door wipes, silky wheel inertia, LCP-safe preloader & page transitions, GPU glowing cursor, and chapter telemetry HUD.

## Setup on Any Machine

### Windows (PowerShell)
```powershell
git clone https://github.com/sodharaj369/agent-skills.git "$env:USERPROFILE\agent-skills"
cd "$env:USERPROFILE\agent-skills"
.\install.ps1
```

### macOS / Linux (Bash)
```bash
git clone https://github.com/sodharaj369/agent-skills.git ~/agent-skills
cd ~/agent-skills
bash install.sh
```

> **Per-project usage:** To use a skill inside just one project repo instead of globally, copy `nexgen-design/` into that project's `.claude/skills/`, `.github/skills/`, or `.agents/skills/` folder.
