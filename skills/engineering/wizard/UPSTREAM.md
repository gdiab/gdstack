# Upstream

- **Source:** Matt Pocock's `wizard` skill, `skills/engineering/wizard` in https://github.com/mattpocock/skills (MIT).
- **Relationship:** vendored. `template.sh` and `agents/openai.yaml` are his files byte for byte. `SKILL.md` is his text with two changes: the `description` value is quoted to satisfy `scripts/check-skills.py`, and a marked `gdstack note` section at the end says which shellcheck findings in the library are expected (SC1087 is a false positive, upstream issue #1295), so an agent doesn't hand-edit the library to silence them.
- **Version:** last changed upstream at `49dd158` (2026-10-09); copied from `main` @ `255351f` (2026-11-29).
- **Why it's here:** no other gdstack skill, and nothing in Superpowers or P-Stack, covers steps only the user can perform. It stays model-invoked, as upstream ships it: the agent should reach for it when it hits such a step, without being asked.
- **One owner:** if Matt Pocock's plugin is enabled again, its `wizard` competes with this one on the same description. Keep only one enabled.

## When upstream changes

Copy his `SKILL.md`, `template.sh` and `agents/openai.yaml` over these, quote the description again, re-append the `gdstack note` section (drop it if upstream fixed the line, and re-run shellcheck to check it still matches), and update the version line above and the row in CREDITS.md.
