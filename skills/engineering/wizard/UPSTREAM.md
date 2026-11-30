# Upstream

- **Source:** Matt Pocock's `wizard` skill, `skills/engineering/wizard` in https://github.com/mattpocock/skills (MIT).
- **Version:** last changed upstream at `49dd158` (2026-10-09); copied from `main` @ `255351f` (2026-11-29).
- **Why it's here:** no other gdstack skill, and nothing in Superpowers or P-Stack, covers steps only the user can perform. It stays model-invoked, as upstream ships it: the agent should reach for it when it hits such a step, without being asked.
- **One owner:** if Matt Pocock's plugin is enabled again, its `wizard` competes with this one on the same description. Keep only one enabled.

## What differs from upstream

- `agents/openai.yaml`: his file byte for byte.
- `SKILL.md`: his text, with the `description` value quoted for `scripts/check-skills.py`, and three marked `gdstack note` sections appended:
  1. Expected shellcheck output: SC1087 on the `ask` prompt line is a false positive (upstream issue #1295, closed as not planned), so an agent doesn't hand-edit the library to silence it.
  2. Values the library can't store safely (multi-line values, apostrophes), routed by what the consumer reads.
  3. How to update the library in a committed wizard.
- `template.sh`: his file except `write_env`, replaced between `>>> gdstack change: write_env` and `<<< gdstack change: write_env`. Upstream empties `.env` and then writes the new contents into it, so an interruption, a full disk or an unreadable `.env` loses the other values (reproduced with an unreadable `.env`; it still reported success). Ours builds the new file beside the real one, keeps the mode with `cp -p`, resolves symlinks so the real file is updated and the link kept, renames it into place, and on any failure warns, returns 1 and leaves `.env` whole. The swap runs in a subshell whose own traps remove the temporary copy on exit, INT or TERM, so no copy of the credentials is left behind, Ctrl-C still stops the wizard at once, and the caller's traps are never touched. Upstream's write-through design exists to keep symlinked `.env` files and their modes (#774, #811); ours keeps both. Not filed upstream: their bar needs a failure seen in a real session.

## Known limitations still in the library

Open upstream issues #1360 (newline values), #1345 (apostrophes), #1500 and #1260 (re-run "Enter keeps current" with quoted values). The second `gdstack note` routes around them.

## Watching upstream

See what changed upstream since the copied version:

```bash
gh api 'repos/mattpocock/skills/commits?path=skills/engineering/wizard&per_page=20' \
  --jq '.[] | .sha[0:7] + " " + .commit.committer.date[0:10] + " " + (.commit.message | split("\n")[0])'
gh api repos/mattpocock/skills/compare/255351f...main \
  --jq '.files[] | select(.filename | startswith("skills/engineering/wizard/")) | .filename + "\n" + (.patch // "")'
```

For each upstream change, decide: take it, take it and adapt it, or skip it. Record the decision and the new version line here. A change to `write_env` is the one that needs care: compare it with ours, keep our failure behavior unless upstream now provides the same guarantee, and run `tests/test_write_env.sh` on bash 3.2 and 5 (`BASH_UNDER_TEST=/bin/bash` picks macOS's 3.2). CI runs it and shellcheck on every push. Upstream's own version fails seven of its cases: the unreadable file, the symlink loop, signals during the swap, and Ctrl-C during a stuck write.

## When upstream changes

Copy his `SKILL.md`, `template.sh` and `agents/openai.yaml` over these. Then quote the description again, re-append the three `gdstack note` sections (drop the shellcheck note if upstream fixed the line, and the values note once the issues above are fixed), put our `write_env` block back in place of his unless the review above decided otherwise, and update the version line and the row in CREDITS.md.
