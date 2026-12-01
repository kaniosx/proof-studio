# Changelog

## Unreleased

### Added — Project and statement (tracer)
- Rails 8.1 application (SQLite, Tailwind, importmap, Hotwire) with local CI via `bin/ci` (rubocop, bundler-audit, importmap audit, brakeman, unit/integration and system tests).
- Projects: list, create and view a project with its documents.
- Documents (`ResearchDocument`): create and view a document whose statement is Markdown with LaTeX math; a blank statement is rejected.
- Statement rendering: Markdown is rendered on the server and inline `$…$` math is typeset in the browser.

### Dependencies
- `commonmarker` gem: server-side Markdown rendering. Its `math_dollars` extension marks `$…$` math as `<span data-math-style="inline">` so Markdown never mangles LaTeX (`_`, `\\`, `*`), and `unsafe: false` drops raw HTML. Output is additionally passed through Rails `sanitize` with an explicit allowlist that keeps `data-math-style`.
- KaTeX 0.19.1, vendored (JS pinned with importmap in `vendor/javascript/katex.js`; `katex.min.css` and fonts in `vendor/assets/stylesheets/katex/`): typesets the math spans in the browser with no CDN or network access at runtime.
