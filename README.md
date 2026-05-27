# code-review-google

An [agentskills.io](https://agentskills.io)–standard skill that teaches AI coding agents to do code review the way Google's open-source [eng-practices](https://github.com/google/eng-practices) guide describes — both from the reviewer side and the author side.

Works with any agent that follows the open Agent Skills spec: **Claude Code**, **Codex**, and any future agent that reads `SKILL.md` files with frontmatter. Antigravity / Gemini / Cursor don't have first-class skill systems, but the skill is still useful as a reference file you can point them at.

## What's inside

- `SKILL.md` — the actual skill content (loaded by AI agents)
- `install.sh` — symlinks the skill into each agent's skills directory
- `LICENSE` — CC-BY 3.0 (derivative of `google/eng-practices`)
- `README.md` — this file

## One-line install on a new machine

```bash
git clone https://github.com/hoyoungsohn/code-review-google.git ~/.agents/skills/code-review-google && \
  bash ~/.agents/skills/code-review-google/install.sh
```

`install.sh` is idempotent — re-running it just re-confirms symlinks.

## What `install.sh` does

It places the skill at the canonical agent-agnostic location `~/.agents/skills/code-review-google/`, then symlinks it into each detected agent's skills directory:

| Agent | Symlinked into |
|-------|----------------|
| Claude Code | `~/.claude/skills/code-review-google` |
| Codex | `~/.codex/skills/code-review-google` |

Agents whose skills directory doesn't exist are silently skipped — so the same script works on machines that only have some of the agents installed.

## Agents without a skill system (Antigravity, Gemini CLI, Cursor)

These don't auto-discover skills. To use this content with them:

- **Antigravity / Cursor**: open `SKILL.md` in the chat / context panel manually, or reference it from your workspace's `AGENTS.md`.
- **Gemini CLI**: reference it from `~/.gemini/GEMINI.md` or your project's `GEMINI.md`:
  ```markdown
  When reviewing or authoring code changes, follow ~/.agents/skills/code-review-google/SKILL.md
  ```

## Updating

Because the skill lives in one canonical location and every agent reads via symlink, an edit to `~/.agents/skills/code-review-google/SKILL.md` is immediately visible to every agent — no re-install needed.

To pull upstream changes:

```bash
cd ~/.agents/skills/code-review-google && git pull
```

## Manual install (no script)

```bash
# 1. Put the skill somewhere stable
git clone https://github.com/hoyoungsohn/code-review-google.git ~/.agents/skills/code-review-google

# 2. Symlink into each agent
ln -sfn ~/.agents/skills/code-review-google ~/.claude/skills/code-review-google
ln -sfn ~/.agents/skills/code-review-google ~/.codex/skills/code-review-google
```

## Uninstall

```bash
rm -f ~/.claude/skills/code-review-google \
      ~/.codex/skills/code-review-google
rm -rf ~/.agents/skills/code-review-google
```

## License

CC-BY 3.0 — see [LICENSE](LICENSE). This skill is a derivative summary of Google's open-source [eng-practices](https://github.com/google/eng-practices) guide (also CC-BY 3.0), restructured and extended for AI-agent consumption. Substantive changes are listed in LICENSE.
