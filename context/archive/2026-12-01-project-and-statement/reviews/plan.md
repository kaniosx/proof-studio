# Review: plan — project-and-statement

## Verdicts
- Substance: PASS
- Feasibility: WARNING
- Architectural fitness: PASS
- Standards-fit: PASS

## Findings

### F1 — `rails new .` in the existing folder conflicts on `.gitignore` and already runs `git init` [Feasibility: Consider]
- **Location:** Phase 1 (`git init`; `rails new` with SQLite, Tailwind and importmap)
- **Detail:** The project root already holds `.gitignore` (with the `.worktrees/` entry `/dx-init` added), `CLAUDE.md`, `docs/` and `context/`. The Rails 8.1.4 app generator writes its own `gitignore.tt`, so `rails new .` stops at an interactive overwrite prompt for `.gitignore`. An agent running non-interactively either hangs or, with `--force`, drops `.worktrees/`. The generator also runs `git init` itself unless `--skip-git` is passed, so the separate `git init` bullet is redundant.
- **Why it matters:** the first command of the tracer can hang or silently lose the ignore entry that `/dx-implement`'s worktrees depend on.
- **Fix:** in Phase 1, replace the `git init` bullet with: move `.gitignore` aside, run `rails new . …` (which also runs `git init`), then re-append `.worktrees/` to the generated `.gitignore`. Alternatively use `--skip` so existing files are kept and add the Rails ignore entries by hand. Pass the generator flags explicitly (`--database=sqlite3 --css=tailwind`; importmap is the default) and skip what a local-only app does not use (`--skip-kamal --skip-thruster --skip-docker`, which also matches the "No dead code" standard).
- **Resolution:** FIXED

### F2 — Phase 1 ships rendered HTML without the sanitiser, which Phase 2 adds later [Feasibility: Consider]
- **Location:** Phase 1 ("Render the statement through commonmarker with `math_dollars` (`unsafe: false`)…"); Phase 2 (sanitiser allowlist); Progress 1.5
- **Detail:** In Phase 1 the commonmarker output has to be marked `html_safe` to render, with no Rails `sanitize` pass yet. `unsafe: false` does neutralise raw HTML, so this is not an XSS hole. However, brakeman (run by `bin/ci` in 1.5) commonly flags `raw` / `html_safe` on model-derived content, which could fail Phase 1's own CI gate. It also leaves the Phase 1 commit with a rendering path that Phase 2 has to wrap.
- **Why it matters:** this risks a red `bin/ci` at the end of the tracer, and the sanitising rule from the approach lands one phase after the code that needs it.
- **Fix:** move the `sanitize(…, tags: …, attributes: %w[data-math-style href title])` call into Phase 1's renderer (it is one line). Phase 2 keeps the tests that prove the allowlist (attribute survives, raw HTML stripped, script not executed), plus `math_dollars_block` and display math.
- **Resolution:** FIXED
