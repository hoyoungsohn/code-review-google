#!/usr/bin/env bash
# install.sh — symlink the code-review-google skill into every agent's
# skills directory on this machine.
#
# Idempotent: safe to re-run. Uses `ln -sfn` so existing symlinks are
# replaced atomically and existing real directories are NOT clobbered
# (the script errors out instead, so you don't lose data).
#
# Source of truth: this directory (wherever it's checked out).
# Targets: each AI agent's per-user skills directory.

set -euo pipefail

# Resolve the directory this script lives in, following symlinks.
SCRIPT_PATH="${BASH_SOURCE[0]}"
while [ -h "$SCRIPT_PATH" ]; do
  DIR="$(cd -P "$(dirname "$SCRIPT_PATH")" && pwd)"
  SCRIPT_PATH="$(readlink "$SCRIPT_PATH")"
  [[ $SCRIPT_PATH != /* ]] && SCRIPT_PATH="$DIR/$SCRIPT_PATH"
done
SKILL_DIR="$(cd -P "$(dirname "$SCRIPT_PATH")" && pwd)"
SKILL_NAME="$(basename "$SKILL_DIR")"

if [ ! -f "$SKILL_DIR/SKILL.md" ]; then
  echo "error: $SKILL_DIR does not look like a skill (no SKILL.md)" >&2
  exit 1
fi

echo "Source of truth: $SKILL_DIR"
echo "Skill name:      $SKILL_NAME"
echo

# Each entry: human-readable label | target parent dir
AGENTS=(
  "Claude Code|$HOME/.claude/skills"
  "Codex|$HOME/.codex/skills"
)

linked=0
skipped=0
errored=0

for entry in "${AGENTS[@]}"; do
  label="${entry%%|*}"
  parent="${entry##*|}"
  target="$parent/$SKILL_NAME"

  if [ ! -d "$parent" ]; then
    printf '  [skip] %-12s (no %s — agent not installed)\n' "$label" "$parent"
    skipped=$((skipped + 1))
    continue
  fi

  if [ -e "$target" ] && [ ! -L "$target" ]; then
    printf '  [FAIL] %-12s %s exists and is not a symlink — refusing to clobber\n' "$label" "$target" >&2
    errored=$((errored + 1))
    continue
  fi

  ln -sfn "$SKILL_DIR" "$target"
  printf '  [ok]   %-12s -> %s\n' "$label" "$target"
  linked=$((linked + 1))
done

echo
echo "Linked $linked, skipped $skipped, errored $errored."

if [ "$errored" -gt 0 ]; then
  echo
  echo "Some targets already exist as real files/dirs. Remove or rename them and re-run." >&2
  exit 1
fi

cat <<'EOF'

Done. The skill auto-triggers when you ask the agent to review a PR/MR/CL,
write a CL description, or respond to review comments. Restart the agent
session once so it picks up the new skill list.

For agents without a skill system (Antigravity, Gemini CLI, Cursor),
reference SKILL.md from your project's AGENTS.md / GEMINI.md / rules file.
EOF
