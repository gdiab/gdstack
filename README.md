# gdstack

George Diab's agent skills. Some are original; some are adapted from people whose skills are worth learning from (credited in [CREDITS.md](CREDITS.md)).

## Install

Claude Code:

```bash
claude plugin marketplace add gdiab/gdstack
claude plugin install gdstack@gdstack
```

Other agents (Codex and others):

```bash
npx skills@latest add gdiab/gdstack
```

## Skills

| Skill | Invoke | What it does |
|---|---|---|
| [`debugging`](skills/engineering/debugging/SKILL.md) | fires on a failed fix, an intermittent or unreproducible failure, a difference between environments, a slowdown, a break after a change or restart, or "debug", "diagnose", "root cause" | Find the root cause before changing code: build a feedback loop that goes red on the exact symptom, minimize it, test falsifiable hypotheses one variable at a time, fix at the source with a regression test at the right seam, and stop after two fixes that did not hold. |
| [`thermo-review`](skills/engineering/thermo-review/SKILL.md) | `/gdstack:thermo-review`, or fires when instructions or a review loop call for a structural review | Extremely strict maintainability review of a diff: structural simplification, file size, branching growth, type and boundary cleanliness. Cursor's standard plus scope detection, per-language guidance (C# legacy and modern, TypeScript, Python, Elixir, Go, Rust, Shell), finding classes and a re-review protocol. |
| [`12-factor-eval`](skills/engineering/12-factor-eval/SKILL.md) | `/gdstack:12-factor-eval` | Score a repository 0 to 3 on each of the twelve factors from evidence in the code, ask about what the code cannot show (deployment target, team, external services), and write a report with per-factor evidence, observations and prioritized recommendations. |
| [`grounded-review`](skills/engineering/grounded-review/SKILL.md) | fires on "review X" in a project with accumulated context | Survey the project's docs, planning corpora, sibling repos and agent memory with a subagent before judging the artifact, then write a review where every claim is tagged confirmed-elsewhere, artifact-only or inferred. |
| [`verification-before-completion`](skills/engineering/verification-before-completion/SKILL.md) | fires before any claim of done, fixed or passing | Jesse Vincent's rule, unchanged: no completion claim without running the verifying command in the same message and reading its output. |
| [`receiving-code-review`](skills/engineering/receiving-code-review/SKILL.md) | fires when review feedback arrives | Jesse Vincent's rule, unchanged: verify feedback against the codebase before implementing, push back with technical reasoning, no performative agreement. |
| [`wizard`](skills/engineering/wizard/SKILL.md) | fires when the agent reaches a step only you can perform: credentials, CI secrets, a third-party dashboard, a one-off migration or cutover | Matt Pocock's skill with a safer `.env` writer and notes on secrets that span lines and on updating committed scripts: generate an interactive bash script that walks you through the steps stage by stage, opening each URL, capturing each value with hidden entry for secrets, writing it to `.env` and GitHub secrets, and confirming before anything irreversible. The agent checks the script statically and does not run it. |
| [`handoff`](skills/workflow/handoff/SKILL.md) | fires on "hand this off", "done for today", "context is getting full" | Route by resume distance: same-day work becomes a background agent seeded with the summary; unknown-time work becomes a durable HANDOFF.md with a single RESUME HERE marker, references instead of restatements, and a suggested-skills list. |
| [`fanout-lanes`](skills/workflow/fanout-lanes/SKILL.md) | fires on "fan out", "parallel lanes", "you orchestrate", or 2+ independent lanes inside Herdr | Run one Claude session per lane, each in its own git worktree and Herdr pane, while this session plans, spawns, waits, harvests and closes them. The orchestrator keeps push, PR, review posts, merge and worktree removal. Needs the `herdr` skill. |
| [`retro`](skills/workflow/retro/SKILL.md) | `/gdstack:retro` | Review a coding session from a short masked digest and propose up to three changes to the agent's environment, each with evidence, a measure and a check date. A per-project ledger brings each proposal back later, so changes that did not help get revised or removed. |
| [`grilling`](skills/workflow/grilling/SKILL.md) | fires on "grill me", "stress-test this plan" | Matt Pocock's skill, unchanged: interview the user in rounds over a design tree, asking the whole settled frontier at once with a recommended answer per question, looking facts up itself and leaving decisions to the user, until nothing is silently assumed. |
| [`grill-me`](skills/workflow/grill-me/SKILL.md) | `/gdstack:grill-me` | Matt Pocock's slash-command entry point to `grilling`, unchanged. |
| [`to-questionnaire`](skills/workflow/to-questionnaire/SKILL.md) | `/gdstack:to-questionnaire` | Matt Pocock's skill, unchanged: when a decision needs what someone else knows, ask you only who it goes to and what you need back, then write a Markdown questionnaire for them, most important questions first, one idea per question, with space for each answer. |
| [`chrome-cdp`](skills/tools/chrome-cdp/SKILL.md) | `/gdstack:chrome-cdp` | Drive the user's real, logged-in Chrome over the DevTools Protocol with one consent click per Chrome session: a bridge daemon holds the single socket and every command routes through it. Includes the daemon, a low-level driver, and a ChatGPT/claude.ai chat-history admin tool. |
| [`session-usage`](skills/tools/session-usage/SKILL.md) | `/gdstack:session-usage` | Report where tokens went across local Claude Code and Codex sessions: context growth, cache rewrites, subagents, tool output and logged cost. Prints metrics only, never message text, and can estimate what a context restart cap would save. |
| [`excalidraw-diagram`](skills/tools/excalidraw-diagram/SKILL.md) | `/gdstack:excalidraw-diagram` | Create native editable Excalidraw diagrams. Validate text dimensions and connector bindings, render previews locally, and inspect the actual editor in light and dark themes. Includes a pinned renderer and regression tests. |
| [`humanizer`](skills/writing/humanizer/SKILL.md) | `/gdstack:humanizer`, or a matching prose-editing or story-development request | Humanize prose, audit writing patterns without edits, or develop an evidence-based nonfiction story before the prose pass. |

## Humanizer

[Humanizer](skills/writing/humanizer/SKILL.md) joins GD stack in 0.5.0. It retains the 33-pattern guide, detect mode, and self-check from gdiab/humanizer 3.1.0, and adds an optional [story-development workflow](skills/writing/humanizer/references/story-development.md) for nonfiction posts and essays. Ordinary edits do not start an interview or restructure the story.

Invoke `/gdstack:humanizer` in the Claude Code plugin, or select `humanizer` when installing skills for another agent. Install just this skill with:

```bash
npx skills@latest add gdiab/gdstack --skill humanizer
```

Future development of this variant lives here. The standalone gdiab/humanizer repository remains available as a legacy package. Install and verify this copy before retiring a duplicate standalone skill; update any project instructions that point directly at the old installation. No automatic uninstall or two-way synchronization is provided. See [maintenance and release order](skills/writing/humanizer/UPSTREAM.md).

## License

MIT. Adapted skills keep their original licenses; see [CREDITS.md](CREDITS.md).
