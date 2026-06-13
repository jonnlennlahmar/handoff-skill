#!/usr/bin/env python3
"""Deterministic verifier: handoff skill achieves stated structural goals."""
from __future__ import annotations

import hashlib
import re
import sys
from pathlib import Path

HOME = Path.home()
SOMA = HOME / ".soma" / "skills" / "handoff"
GROK = HOME / ".grok" / "skills" / "handoff"
SKILLS_MD = HOME / ".grok" / "skills" / "soma" / "skills.md"

REQUIRED_FILES = [
    "SKILL.md",
    "references/grok.md",
    "references/template.md",
    "workflows/Handoff.md",
]

# Assertion IDs for verified-task traceability
ASSERTIONS: list[tuple[str, str]] = []


def check(aid: str, ok: bool, detail: str) -> None:
    status = "PASS" if ok else "FAIL"
    ASSERTIONS.append((aid, status))
    print(f"{status} {aid}: {detail}")
    if not ok:
        raise AssertionError(f"{aid}: {detail}")


def read(path: Path) -> str:
    return path.read_text(encoding="utf-8")


def main() -> int:
    print("=== handoff skill verifier ===\n")

    # A1: canonical file tree exists in Soma home
    for rel in REQUIRED_FILES:
        p = SOMA / rel
        check("A1", p.is_file(), f"Soma home has {rel} ({p})")

    # A2: Grok projection mirrors Soma (byte-identical)
    for rel in REQUIRED_FILES:
        s, g = SOMA / rel, GROK / rel
        check("A2", g.is_file(), f"Grok projection has {rel}")
        if s.is_file() and g.is_file():
            sh = hashlib.sha256(s.read_bytes()).hexdigest()
            gh = hashlib.sha256(g.read_bytes()).hexdigest()
            check("A2", sh == gh, f"{rel} soma/grok hash match")

    # A3: SKILL frontmatter contract
    skill = read(SOMA / "SKILL.md")
    check("A3", 'name: handoff' in skill, "frontmatter name: handoff")
    check("A3", "argument-hint:" in skill, "argument-hint present")
    check("A3", "/handoff" in skill, "trigger /handoff present")

    # A4: distinguishes handoff from compaction alternatives
    for tool in ("**/handoff**", "/compact", "/fork", "/flush", "soma session handoff"):
        needle = tool.replace("**", "")
        check("A4", needle in skill, f"SKILL.md mentions {needle}")

    # A5: goal-directed new-session intent (not in-place compaction)
    check(
        "A5",
        "new, focused session" in skill.lower() or "new, focused session" in skill,
        "states new focused session purpose",
    )
    check("A5", "do not summarize the whole thread" in skill.lower(), "explicitly not compaction-style summary")

    # A6: workflow covers parse, gather, write, deliver
    workflow = read(SOMA / "workflows" / "Handoff.md")
    for step in ("Confirm goal", "Extract", "Compose document", "Write file", "Report to user"):
        check("A6", step in workflow, f"workflow includes '{step}'")

    # A7: mandatory deliverables in workflow
    check("A7", "Suggested skills" in workflow and "mandatory" in workflow.lower(), "suggested skills mandatory")
    check("A7", "Suggested first message" in workflow, "first message mandatory in workflow")

    # A8: template has required handoff sections
    template = read(SOMA / "references" / "template.md")
    for section in (
        "Suggested first message",
        "Current state",
        "COMPLETED",
        "IN PROGRESS",
        "NEXT",
        "BLOCKERS",
        "Artifacts",
        "Suggested skills",
        "Failed approaches",
    ):
        check("A8", section in template, f"template has '{section}'")

    # A9: Grok overlay — policy-safe default destination
    grok_ref = read(SOMA / "references" / "grok.md")
    check("A9", "grok-handoffs" in grok_ref, "default temp grok-handoffs dir documented")
    check("A9", "SCRATCHPAD" in grok_ref, "private SCRATCHPAD destination documented")
    check("A9", "sanitize" in grok_ref.lower(), "sanitized public write path documented")
    check("A9", "hook_denied" in grok_ref or "policy" in grok_ref.lower(), "policy/hook fallback documented")

    # A10: receiver contract — read FULL file
    check("A10", "FULL file" in skill, "receiver contract requires reading FULL file")

    # A11: quality bar — forward-looking, disposable
    check("A11", "Forward-looking" in skill or "forward-looking" in skill.lower(), "quality bar forward-looking")
    check("A11", "Disposable" in skill or "disposable" in skill.lower(), "quality bar disposable")
    check("A11", "do not duplicate" in skill.lower(), "no-duplication rule in SKILL.md")

    # A12: registered in projected skills index
    skills_md = read(SKILLS_MD) if SKILLS_MD.is_file() else ""
    check("A12", "## handoff" in skills_md, "skills.md lists handoff")
    check("A12", str(SOMA).replace("\\", "/") in skills_md or str(SOMA) in skills_md, "skills.md points at Soma home path")

    # A13: description enables auto-invocation (non-trivial length + handoff keywords)
    desc_match = re.search(r"description:\s*\|\s*\n((?:\s+.+\n)+)", skill)
    desc = desc_match.group(1) if desc_match else ""
    check("A13", len(desc) > 80, f"description length {len(desc)} > 80")
    check("A13", "/handoff" in desc, "description mentions /handoff")

    print(f"\n=== ALL {len([a for a in ASSERTIONS if a[1]=='PASS'])} ASSERTIONS PASSED ===")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except AssertionError as e:
        print(f"\nVERIFIER FAILED: {e}", file=sys.stderr)
        passed = sum(1 for _, s in ASSERTIONS if s == "PASS")
        print(f"Passed {passed}/{len(ASSERTIONS)} before failure", file=sys.stderr)
        raise SystemExit(1)