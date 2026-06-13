#!/usr/bin/env sh
# Install the handoff skill into one or more agent harnesses.
# Portable POSIX sh — works on macOS, Linux, and Windows Git Bash/WSL.
# No soma, no symlinks: it copies the skill folder into each harness's skills dir.
#
# Usage:
#   ./install.sh                       # install into every detected harness
#   ./install.sh --target claude       # install into specific harness(es)
#   ./install.sh --target codex --target pi
#   ./install.sh --target agents       # shared dir scanned by Codex + Pi
#   ./install.sh --list                # show resolved destinations, install nothing
#
# Targets: claude | codex | pi | grok | agents
set -eu

SRC="$(cd "$(dirname "$0")" && pwd)"
SKILL_NAME="handoff"
ITEMS="SKILL.md references workflows scripts"
AUTO_TARGETS="claude codex pi grok"   # 'agents' is opt-in (avoids Codex/Pi double-load)

usage() {
    sed -n '2,14p' "$0" | sed 's/^# \{0,1\}//'
}

dest_for() {
    case "$1" in
        claude) printf '%s' "$HOME/.claude/skills/$SKILL_NAME" ;;
        codex)  printf '%s' "$HOME/.codex/skills/$SKILL_NAME" ;;
        pi)     printf '%s' "$HOME/.pi/agent/skills/$SKILL_NAME" ;;
        grok)   printf '%s' "$HOME/.grok/skills/$SKILL_NAME" ;;
        agents) printf '%s' "$HOME/.agents/skills/$SKILL_NAME" ;;
        *)      printf '' ;;
    esac
}

home_for() {
    case "$1" in
        claude) printf '%s' "$HOME/.claude" ;;
        codex)  printf '%s' "$HOME/.codex" ;;
        pi)     printf '%s' "$HOME/.pi" ;;
        grok)   printf '%s' "$HOME/.grok" ;;
        agents) printf '%s' "$HOME/.agents" ;;
        *)      printf '' ;;
    esac
}

TARGETS=""
LIST_ONLY=0
while [ $# -gt 0 ]; do
    case "$1" in
        --target) shift; [ $# -gt 0 ] || { echo "--target needs a value" >&2; exit 2; }; TARGETS="$TARGETS $1" ;;
        --target=*) TARGETS="$TARGETS ${1#--target=}" ;;
        --list) LIST_ONLY=1 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "unknown argument: $1" >&2; exit 2 ;;
    esac
    shift
done

if [ -z "$TARGETS" ]; then
    for t in $AUTO_TARGETS; do
        [ -d "$(home_for "$t")" ] && TARGETS="$TARGETS $t"
    done
fi

if [ -z "$TARGETS" ]; then
    echo "No harnesses detected and no --target given. Use --target claude|codex|pi|grok|agents." >&2
    exit 1
fi

for item in $ITEMS; do
    [ -e "$SRC/$item" ] || { echo "missing source item: $SRC/$item" >&2; exit 1; }
done

install_one() {
    t="$1"
    dest="$(dest_for "$t")"
    if [ -z "$dest" ]; then echo "skip unknown target: $t" >&2; return; fi
    if [ "$LIST_ONLY" -eq 1 ]; then echo "$t -> $dest"; return; fi
    mkdir -p "$dest"
    for item in $ITEMS; do
        rm -rf "$dest/$item"
        cp -R "$SRC/$item" "$dest/$item"
    done
    echo "installed $t -> $dest"
}

for t in $TARGETS; do install_one "$t"; done
