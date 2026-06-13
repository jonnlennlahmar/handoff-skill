---
name: handoff
description: |
  Goal-directed session handoff for a fresh agent thread (Amp-style extraction, not lossy compaction). Use when the user runs /handoff, asks to hand off context, start a new session with a focused goal, split work to another thread, or preserve continuity before ending a session. Argument is the goal for the next session — e.g. "/handoff implement phase one of the plan" or "/handoff debug the checkout 400 error".
argument-hint: "What will the next session be used for?"
triggers:
  - /handoff
  - hand off
  - handoff to new session
  - start a new thread for
  - session handoff
  - pass context to new session
---

# handoff

Extract what matters for a **new, focused session** — do not summarize the whole thread for in-place compaction. The user names the next-session goal; you produce a disposable transfer document plus a copy-paste first message.

## When to use (vs other tools)

| Tool | Use when |
|------|----------|
| **handoff** | Split to a **new** session with a **specific goal**; keep current thread clean |
| `/compact` | Stay in **same** thread; recover context-window headroom |
| `/fork` | Branch within Grok with a **copy** of full conversation history |
| `/flush` | Save **durable lessons** to long-term memory |
| `soma session handoff` | Append structured note to project progress JSON (optional, see below) |

## Substrate overlays

- **Grok:** Read `references/grok.md` before writing the handoff file or invoking lifecycle hooks.
- Other substrates: follow the same portable workflow; default write location is the OS temp directory.

## Workflow

Start with `workflows/Handoff.md` for the full step list. Summary:

1. **Parse the goal** — User arguments (or a short clarifying question) define what the *next* session will do. Everything else is out of scope for the handoff doc.
2. **Gather** — Decisions, blockers, COMPLETED / IN PROGRESS / NEXT, artifact paths (plans, ISAs, reports), relevant files to read (with order), failed approaches worth avoiding.
3. **Do not duplicate** — Point at existing artifacts by path or URL. Never paste large plan bodies, telos text, or live profile content.
4. **Redact** — No API keys, passwords, or PII.
5. **Suggested skills** — List skills the receiver should invoke first (from projected `skills/soma/skills.md` or known project skills), with one line each on why.
6. **Write** — Use `references/template.md` structure. Pick destination per `references/grok.md` (Grok) or temp dir (default).
7. **Optional Soma persist** — If project-scoped work has an active progress file, offer `soma session handoff <project> "<one-line summary>"`.
8. **Deliver** — Print absolute path to the handoff file and the **Suggested first message** block (copy-paste ready). Tell the user to start a new session and paste it.

## Receiver contract

When continuing from a handoff file: **read the FULL file** before acting. Do not skim. Artifacts referenced in the doc are authoritative; the handoff is the map, not the source of truth for their contents.

## Quality bar

- Forward-looking: optimized for what the *next* agent will **do**, not a transcript of what happened.
- Specific next step: concrete action, not "continue working."
- Honest blockers: if stuck, say why.
- Disposable: handoff files are working documents, not permanent repo docs (unless the user explicitly asks to keep one in the workspace).

## Verification (optional)

Regression scripts live in `scripts/`:

- `scripts/verify-handoff-skill.py` — structural/install checks (skill files, projection sync, template contract)
- `scripts/verify-handoff-output.py <handoff.md>` — behavioral check that a produced handoff matches `references/template.md`

Run after editing this skill or validating `/handoff` output: `uv run python <skill_dir>/scripts/verify-handoff-skill.py`