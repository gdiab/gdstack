# Upstream

- **Source:** Matt Pocock's `wizard` skill, `skills/engineering/wizard` in https://github.com/mattpocock/skills (MIT).
- **Relationship:** vendored. `template.sh` and `agents/openai.yaml` are his files byte for byte. `SKILL.md` is his text with two changes: the `description` value is quoted to satisfy `scripts/check-skills.py`, and three marked `gdstack note` sections at the end: which shellcheck findings in the library are expected (SC1087 is a false positive, upstream issue #1295), so an agent doesn't hand-edit the library to silence them; how to route values the library can't store safely around `ask`/`write_env`, by what the consumer reads; and how to update a committed wizard's library.
- **Version:** last changed upstream at `49dd158` (2026-10-09); copied from `main` @ `255351f` (2026-11-29).
- **Why it's here:** no other gdstack skill, and nothing in Superpowers or P-Stack, covers steps only the user can perform. It stays model-invoked, as upstream ships it: the agent should reach for it when it hits such a step, without being asked.
- **One owner:** if Matt Pocock's plugin is enabled again, its `wizard` competes with this one on the same description. Keep only one enabled.

## Known limitations in the library

Kept unchanged on purpose; the second gdstack note routes around the first two.

- Multi-line values and some quoting: open upstream issues #1360 (newline values), #1345 (apostrophes), #1500 and #1260 (re-run "Enter keeps current" with quoted values).
- `write_env` empties `.env` before writing the new contents, so an interruption mid-write, a full disk, or an unreadable `.env` can lose other values. Upstream moved to this write-through design on purpose to keep symlinked `.env` files and their modes (#774, #811). Not filed upstream: their bar needs a failure seen in a real session.

Recheck these when upstream changes, and drop the second note once the issues are fixed.

## When upstream changes

Copy his `SKILL.md`, `template.sh` and `agents/openai.yaml` over these, quote the description again, re-append the three `gdstack note` sections (drop the shellcheck note if upstream fixed the line, and the values note once the issues above are fixed), and update the version line above and the row in CREDITS.md.
