# Grok overlay — handoff skill

Load this reference when executing `handoff` on the Grok substrate.

## Write destinations (policy-safe)

PreToolUse denies writes of **private Soma context** into **public workspace** files. Handoff content often touches telos, profile, or Soma-home paths after reads — sanitize before any public-repo write.

| Destination | When | Notes |
|-------------|------|-------|
| `%TEMP%\grok-handoffs\` (Windows) or OS temp `grok-handoffs/` | **Default** | Disposable; preferred for cross-session transfer |
| Soma `memory/SCRATCHPAD/handoffs/` | Full detail with private path context allowed | Policy-allowed private destination |
| Current workspace (e.g. `grok-temp/`) | Only if **sanitized** | No literal private-root path strings; no pasted telos/profile text |
| Chat inline only | Quick handoff | Session-private; no file |

Create the output directory if missing. Filename: `YYYY-MM-DD-<slug>.md` where slug is a kebab-case hint from the goal (max ~40 chars).

## Optional pre-handoff persist

When an Algorithm run or active ISA is in play:

```powershell
bun run soma lifecycle algorithm-observed
```

Run from the Soma repo (`soma-fork`) or via `soma.cmd` if available. Failure is non-fatal — note it in the handoff doc. This mirrors what PreCompact does; handoff does not require waiting for compaction.

## Grok-specific context to capture

When relevant to the stated goal, include:

- Session id (if known from environment or session metadata)
- Workspace root / cwd
- Open todos from `todo_write` (ids + text)
- Active ISA slug (pointer to projected active-isa file — do not paste full ISA body)
- Hook incidents (e.g. `hook_denied` on Write) with what was blocked and safe alternatives

## Suggested skills for Grok receivers

Prefer skills that exist under the projected skills tree. Common pairings:

| Next-session goal | Often invoke |
|-------------------|--------------|
| Verify/fix with criteria | `verified-task`, `the-algorithm` |
| Implement a plan | `execute-plan`, `implement`, `ce-work` |
| Design before build | `design`, `ISA` |
| Review changes | `check-work`, `review` |
| Soma install/rebase | `the-algorithm` + read upstream-impact docs |

## First message format

End every handoff with a fenced block the user can paste into a **new** Grok session:

```markdown
Continue from <absolute-path-to-handoff.md>.

Goal for this session: <one sentence>

Read the handoff file in full first. Key artifacts: <comma-separated paths>.
```

## What not to do on Grok

- Do not use `/compact` as a substitute for handoff when the user wants a **new** focused thread.
- Do not write handoff files that embed private markers into public workspace paths (see policy above).
- Do not duplicate content already in repo artifacts — reference paths only.