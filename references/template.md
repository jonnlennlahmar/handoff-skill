# Handoff document template

Use this structure when writing the handoff file. Omit sections that do not apply; keep the doc tight.

```markdown
---
title: "Handoff — <short goal>"
created: YYYY-MM-DD
source_session: <session id or "unknown">
goal: "<next-session goal in one sentence>"
workspace: "<workspace root if relevant>"
---

# Handoff — <short goal>

**Next session goal:** <repeat goal>

## Suggested first message

\`\`\`
<paste-ready block for new session — see references/grok.md on Grok>
\`\`\`

## Decisions (do not re-litigate)

- <decision> — <one-line rationale>

## Current state

| Area | Status |
|------|--------|
| COMPLETED | <specific accomplishments> |
| IN PROGRESS | <what is partially done> |
| NEXT | <single concrete next action> |
| BLOCKERS | <none or specific blocker> |

## Failed approaches (avoid repeating)

- <what was tried> — <why it failed or was abandoned>

## Artifacts (read these; do not duplicate)

| Artifact | Path | Why it matters |
|----------|------|----------------|
| ... | `<absolute or repo-relative path>` | ... |

## Relevant files (read order)

1. `<path>` — <why>
2. ...

## Suggested skills

- `/<skill>` — <why for this goal>

## Policy / safety notes

- <e.g. sanitize paths for public writes; hook denied earlier; secrets redacted>

## Optional CLI follow-ups

- `soma session resume <project>` — if project progress exists
- `soma doctor --substrate grok` — if install/projection health is in scope
```

Keep total length proportional to goal complexity. Prefer pointers over prose.