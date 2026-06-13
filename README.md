# handoff

Goal-directed session handoff for a fresh agent thread (Amp-style extraction, not lossy compaction).

Use when the user runs `/handoff`, asks to hand off context, start a new session with a focused goal, split work to another thread, or preserve continuity before ending a session.

**Argument:** the goal for the next session — e.g. `/handoff implement phase one of the plan` or `/handoff debug the checkout 400 error`.

## Triggers
- `/handoff`
- hand off
- handoff to new session
- start a new thread for ...
- session handoff
- pass context to new session

## When to use (vs other tools)

| Tool          | Use when |
|---------------|----------|
| **handoff**   | Split to a **new** session with a **specific goal**; keep current thread clean |
| `/compact`    | Stay in **same** thread; recover context-window headroom |
| `/fork`       | Branch within Grok with a **copy** of full conversation history |
| `/flush`      | Save **durable lessons** to long-term memory |
| `soma session handoff` | Append structured note to project progress JSON (optional) |

## Quick start for receivers
1. Start a **new** session.
2. Read the handoff file in full (it is the map).
3. Paste the **Suggested first message** block.
4. Key artifacts are referenced by path — read them as directed.

## Repository contents

- `SKILL.md` — Skill definition, contract, quality bar, and usage instructions (this is the primary skill file for soma/Grok projections).
- `workflows/Handoff.md` — Executable step-by-step workflow.
- `references/`
  - `template.md` — The canonical structure for produced handoff documents.
  - `grok.md` — Grok-specific overlays (write destinations, context to capture, suggested skills, first-message format, policy notes).
- `scripts/`
  - `verify-handoff-skill.py` — Structural and install checks.
  - `verify-handoff-output.py` — Validates that a produced handoff matches the template/contract.

## Verification

After changes:

```powershell
uv run python scripts/verify-handoff-skill.py
uv run python scripts/verify-handoff-output.py path\to\some-handoff.md
```

## Notes

- This is a portable copy of the `handoff` skill originally managed via the soma system (source of truth under `~/.soma/skills/handoff`).
- Handoff files are **disposable working documents** optimized for the *next* agent, not permanent records.
- Forward-looking, specific, honest about blockers, and goal-scoped only.

For the full internal specification and workflow, start with `SKILL.md`.
