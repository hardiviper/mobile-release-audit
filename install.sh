#!/usr/bin/env bash
# Install the mobile-release-audit skill (and optional auditor agent) for OpenCode, Claude Code, or any
# Agent Skills client.
#
#   ./install.sh                      # OpenCode, current project  -> ./.opencode/skills/...
#   ./install.sh --global             # OpenCode, all projects     -> ~/.config/opencode/skills/...
#   ./install.sh --target claude      # Claude Code                -> ./.claude/skills/...
#   ./install.sh --target agents      # generic .agents folder     -> ./.agents/skills/...
#   ./install.sh --no-agent           # skip the OpenCode auditor agent
#   ./install.sh --project-dir PATH   # install into another project (default: current directory)
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCOPE="project"; TARGET="opencode"; WITH_AGENT=1; PROJECT_DIR="$(pwd)"

while [ $# -gt 0 ]; do
  case "$1" in
    --global) SCOPE="global" ;;
    --project) SCOPE="project" ;;
    --target) TARGET="${2:?--target needs opencode|claude|agents}"; shift ;;
    --no-agent) WITH_AGENT=0 ;;
    --project-dir) PROJECT_DIR="$(cd "${2:?--project-dir needs a path}" && pwd)"; shift ;;
    -h|--help) sed -n '2,12p' "$0"; exit 0 ;;
    *) echo "unknown option: $1" >&2; exit 1 ;;
  esac
  shift
done

if [ "$SCOPE" = "global" ]; then
  case "$TARGET" in
    opencode) SKILLS="$HOME/.config/opencode/skills"; AGENTS="$HOME/.config/opencode/agents" ;;
    claude)   SKILLS="$HOME/.claude/skills"; AGENTS="" ;;
    agents)   SKILLS="$HOME/.agents/skills"; AGENTS="" ;;
    *) echo "bad --target" >&2; exit 1 ;;
  esac
else
  case "$TARGET" in
    opencode) SKILLS="$PROJECT_DIR/.opencode/skills"; AGENTS="$PROJECT_DIR/.opencode/agents" ;;
    claude)   SKILLS="$PROJECT_DIR/.claude/skills"; AGENTS="" ;;
    agents)   SKILLS="$PROJECT_DIR/.agents/skills"; AGENTS="" ;;
    *) echo "bad --target" >&2; exit 1 ;;
  esac
fi

DEST="$SKILLS/mobile-release-audit"
mkdir -p "$SKILLS"
rm -rf "$DEST"
cp -R "$SRC/skills/mobile-release-audit" "$DEST"
chmod +x "$DEST/scripts/preflight.sh" 2>/dev/null || true
echo "skill installed: $DEST"

if [ "$WITH_AGENT" = "1" ] && [ -n "$AGENTS" ]; then
  mkdir -p "$AGENTS"
  cp "$SRC/agents/release-auditor.md" "$AGENTS/release-auditor.md"
  echo "agent installed: $AGENTS/release-auditor.md  (edit its 'model:' line to your strongest model)"
fi

echo
echo "Next: open your agent in the app project and say:"
echo "  Use the mobile-release-audit skill to audit this app before release."
