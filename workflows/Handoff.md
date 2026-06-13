# Handoff workflow

Executable steps for the `handoff` skill.

## 1. Confirm goal

- If the user passed arguments after `/handoff`, that text **is** the next-session goal.
- If no goal was given, ask once: "What should the next session focus on?"
- Do not proceed without a clear goal — handoff quality depends on it.

## 2. Extract (goal-filtered)

From the current session, pull only what the next agent needs for **that goal**:

- Decisions already made
- COMPLETED / IN PROGRESS / NEXT / BLOCKERS
- Artifact paths (plans, ISAs, markdown reports, open PRs) — paths only
- Files to read, in order
- Approaches that failed (with enough detail to avoid retry)
- Open todos if any were seeded

Skip tangents, tool-call noise, and content recoverable from git or named artifacts.

## 3. Choose write destination

On Grok: follow `references/grok.md` destination table (default: temp dir).

Elsewhere: OS temp `grok-handoffs/` or equivalent.

## 4. Compose document

- Apply `references/template.md`
- Redact secrets and PII
- **Suggested skills** section is mandatory — scan projected skill registry or session context for fits
- **Suggested first message** section is mandatory

## 5. Write file

- `Write` to the chosen destination
- If Write is denied by policy (hook_denied), retry with: (a) sanitized content to workspace, (b) private SCRATCHPAD path, or (c) deliver inline in chat and tell the user no file was written

## 6. Optional persistence

If the work maps to a named project with session progress:

```text
soma session handoff <project> "<COMPLETED: ... IN PROGRESS: ... NEXT: ...>"
```

Only run if the user agrees or the skill was invoked at a clear stopping point.

## 7. Report to user

Return:

1. Absolute path to the handoff file (or "inline only" if no file)
2. The suggested first message in a copy-paste fence
3. One line: "Start a new session and paste the first message."

Do not start the next session's work in the current turn unless the user asks to continue here instead.