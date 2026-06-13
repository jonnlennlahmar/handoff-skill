# handoff

Goal-directed session handoff for a fresh agent thread (Amp-style extraction, not lossy compaction).

Use when you run `/handoff`, ask to hand off context, start a new session with a focused goal, split work to another thread, or preserve continuity before ending a session.

**Argument:** the goal for the next session — e.g. `/handoff implement phase one of the plan` or `/handoff debug the checkout 400 error`.

This skill is **harness-agnostic** and has **no external dependencies**. It runs the same in Claude Code, Codex, Pi, and Grok, on Windows, macOS, and Linux. It needs only the host agent's file-write tool — no `soma`, no projector, no extra runtime.

## Triggers

Auto-invocation is driven by the `description` field in `SKILL.md` (every supported harness decides this from the description — there is no separate `triggers:` list). It fires on:

- `/handoff`
- "hand off" / "session handoff"
- "start a new thread for ..."
- "pass context to a new session"

## When to use (vs other tools)

Described by function — exact command names vary by harness.

| Function | Use when | This skill? |
|----------|----------|-------------|
| **handoff** | Split to a **new** session with a **specific goal**; keep the current thread clean | ✅ |
| in-place compaction (often `/compact`) | Stay in the **same** thread; recover context-window headroom | no |
| branch / fork the thread | Continue with a **copy** of full conversation history | no |
| durable memory write | Save **long-term lessons**, not a session transfer | no |

## Install

A "skill" here is just this folder containing `SKILL.md` plus its `references/` and `scripts/`. Every supported harness loads it by dropping the folder into a skills directory. Pick the path for your harness (you can install into more than one):

| Harness | Personal (all projects) | Project-local |
|---------|-------------------------|---------------|
| Claude Code | `~/.claude/skills/handoff/` | `<repo>/.claude/skills/handoff/` |
| Codex CLI | `~/.codex/skills/handoff/` | `<repo>/.codex/skills/handoff/` |
| Pi | `~/.pi/agent/skills/handoff/` | `<repo>/.pi/skills/handoff/` |
| Grok | `~/.grok/skills/handoff/` | — |
| **Shared** (Codex + Pi both scan it) | `~/.agents/skills/handoff/` | `<repo>/.agents/skills/handoff/` |

> Installing once into `~/.agents/skills/handoff/` makes the skill visible to **both** Codex and Pi. Pi can additionally be pointed at `~/.claude/skills` via its `settings.json` (`{ "skills": ["~/.claude/skills"] }`), so a single copy can serve several agents.

### Scripted install

From the repo root:

```sh
# macOS / Linux
./install.sh                # installs into every detected harness
./install.sh --target claude --target codex   # or pick specific ones
```

```powershell
# Windows (PowerShell 7+)
./install.ps1               # installs into every detected harness
./install.ps1 -Target claude,pi
```

Both installers copy the skill folder (no symlinks required, no `soma`), create missing skills directories, and report exactly where they wrote.

## Quick start for receivers

1. Start a **new** session.
2. Read the handoff file in full (it is the map).
3. Paste the **Suggested first message** block from the handoff doc.
4. Key artifacts are referenced by path — read them as directed.

## Repository contents

- `SKILL.md` — harness-agnostic skill definition, contract, and quality bar.
- `workflows/Handoff.md` — executable step-by-step workflow.
- `references/`
  - `template.md` — canonical structure for produced handoff documents.
  - `destinations.md` — portable per-OS temp paths and the canonical first-message format (the fallback when no overlay applies).
  - `claude-code.md`, `codex.md`, `pi.md`, `grok.md` — optional per-harness overlays (install path, write destination, sibling tools, first-message extras).
- `scripts/`
  - `verify-handoff-skill.py` — structural/portability checks (repo-relative; no install required).
  - `verify-handoff-output.py` — validates that a produced handoff matches the template.
- `install.sh` / `install.ps1` — cross-platform installers.

## Verification

Run from the repo root with whichever Python launcher you have:

```sh
python3 scripts/verify-handoff-skill.py
python3 scripts/verify-handoff-output.py /path/to/some-handoff.md
```

```powershell
uv run python scripts\verify-handoff-skill.py
uv run python scripts\verify-handoff-output.py C:\path\to\some-handoff.md
```

The structural verifier resolves paths relative to the repo and needs no soma/grok install — or any external dependency.

## Notes

- Handoff files are **disposable working documents** optimized for the *next* agent, not permanent records.
- Forward-looking, specific, honest about blockers, and goal-scoped only.
- Harness-specific behavior lives in `references/*.md` overlays; the core is identical everywhere.
- `soma` (and any other project tooling) is **optional**: the Grok overlay documents soma calls as opt-in sugar, gated on soma being installed. Nothing in the skill requires it.

For the full specification and workflow, start with `SKILL.md`.
