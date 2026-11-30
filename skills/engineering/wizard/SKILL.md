---
name: wizard
description: "Generate an interactive bash wizard that walks a human through steps only they can perform. Use when provisioning infrastructure, setting up credentials or CI secrets, walking an unfamiliar third-party dashboard, or running a one-off migration or cutover. Don't invoke this for steps the agent can perform itself."
---

# Wizard

A **wizard** is a bash script that walks a human, step by step, through a manual procedure that's tedious to do by hand and tedious to re-explain to an AI every time. It opens each URL, says exactly what to click and copy, captures the values, writes them where they belong (`.env`, GitHub secrets), confirms at every stage, and shows how many stages are left. It might configure third-party services, run a one-off migration, or move the project from one state to another.

The delightful UX is already solved by [template.sh](template.sh): stage-by-stage progress, confirmation gates, cross-platform URL opening (including WSL), hidden secret entry, idempotent `.env` upserts, `gh secret`/`gh variable` writes, and a closing summary. **Your job is only to scope the procedure and author its stages.** The library above the `STAGES` marker is identical in every wizard; that consistency is the point: never hand-edit it.

A wizard is ephemeral by default: built for one run, saved to a scratch or `scripts/` path, deleted when the job's done. Commit it only when the user wants a repeatable setup path that should live in the repo.

## Process

### 1. Scope the procedure

Work out every manual step the human must take and every value that gets captured along the way. Read the repo first, don't ask cold:

- For setup: `.env`, `.env.example`, `.env.*`, `README`, `docker-compose*`, framework config, and `.github/workflows/*` (every `secrets.*` / `vars.*` reference is a value the wizard must produce).
- For a migration or transition: the current state, the target state, and the irreversible actions between them.

Then show the user the ordered list of stages and the values each produces, and confirm: they may add, drop, or reorder.

**Done when:** every stage is named in order, and for each captured value you know (a) where the human gets it, (b) where it's written (`.env`, a GitHub secret, both, or nowhere; some stages are pure actions), and (c) whether it's secret (hidden entry) or public.

### 2. Map each stage's journey

For each stage, write the precise path a human follows: which URL to open, what to do there, where a value is shown, which variable it fills: e.g. "Dashboard → Developers → API keys → Reveal test key → copy". Where you don't actually know the current UI or the exact command, say so and ask the user or check the docs: never invent steps that may not exist.

**Done when:** every stage traces to concrete instructions a stranger could follow.

### 3. Author the wizard

Copy `template.sh` to the target path. Replace the example stage with one `stage` per step, in dependency order. Use the library helpers: `stage`, `say`/`step`, `open_url`, `ask`/`ask_secret`, `write_env`, `set_secret`/`set_var`, `pause`/`confirm`. Set `TOTAL_STAGES` to the number of stages you wrote.

Hold the bar the template sets: open the URL before asking for its value, use `ask_secret` for anything secret, `write_env` every persisted value, `set_secret` only the values CI actually needs, and `confirm` before any irreversible action. Each `stage` clears the screen so only the current step is visible: keep a stage to one focused task so nothing the human needs scrolls away. Don't touch the library above the marker.

### 4. Verify and hand off

- `bash -n <script>`; run `shellcheck` if available.
- `chmod +x <script>`.
- Don't run it end-to-end yourself: it opens browsers and blocks on human input. Trace it statically instead: every value from step 1 is captured and lands where step 1 said, and every `set_secret` name exactly matches a `secrets.*` reference in CI.
- Tell the user how to run it. If it's a repeatable setup path, commit it and link it from the README so the next person runs the script instead of asking an AI.

<!-- gdstack addition: not upstream text -->
## gdstack note: expected shellcheck output

`shellcheck` reports two things in the library that you must leave alone. SC1087 (error) on the `[Enter keeps current]` prompt line in `ask` is a false positive: bash expands `$e` and prints the bracket as text (upstream issue #1295, closed as not planned). SC2329 (info) flags helpers your stages don't call. Neither one is a reason to edit the library. Fix only findings in the stages you wrote.

## gdstack note: values the library can't store safely

`ask` and `ask_secret` read one line, and `write_env` writes one `KEY='value'` line. Don't use them for a value that spans lines (a PEM private key, a pretty-printed service-account JSON) or contains an apostrophe: a pasted multi-line value is cut at the first line, and the remaining lines answer the next prompts. Route such a value by what its consumer reads:

- **The consumer reads a file path** (check its docs or code, for example `GOOGLE_APPLICATION_CREDENTIALS`): have a stage tell the human where to save the value as a file outside the repo, `ask` for that path, check that the file exists and the path has no apostrophe, and `write_env` the path. If CI needs the content, set the secret from the file in its own stage (`gh secret set NAME < "$path"`), not through `set_secret`.
- **The consumer needs the value itself:** don't capture it. Give the human a stage that says exactly where to put it by hand, `pause` until they confirm, and add it to the closing summary as done by hand.

## gdstack note: committed wizards

Everything above the `STAGES` marker is the library, and the stages sit below it. When you commit a wizard, add a comment line under the marker naming the gdstack version it was built from. To update a committed wizard, replace everything above its marker with the same part of the current `template.sh`, change the version comment to the new gdstack version, keep the stages, and verify it again (step 4).
