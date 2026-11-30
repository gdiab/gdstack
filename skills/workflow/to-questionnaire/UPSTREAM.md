# Upstream

- **Source:** Matt Pocock's `to-questionnaire` skill, `skills/productivity/to-questionnaire` in https://github.com/mattpocock/skills (MIT).
- **Relationship:** vendored. `agents/openai.yaml` is his file byte for byte. `SKILL.md` is his text with one change: the `description` value is quoted to satisfy `scripts/check-skills.py`.
- **Version:** last changed upstream at `4588b32` (2026-10-05); copied from `main` @ `255351f` (2026-11-29).
- **Why it's here:** no gdstack skill writes questions for someone else to answer; `grilling` interviews the user about the subject instead. User-invoked only, as upstream ships it.
- **One owner:** if Matt Pocock's plugin is enabled again, its `to-questionnaire` duplicates this one. Keep only one enabled.

## When upstream changes

Copy his `SKILL.md` and `agents/openai.yaml` over these, quote the description again, and update the version line above and the row in CREDITS.md.
