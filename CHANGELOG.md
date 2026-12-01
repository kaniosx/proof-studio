# Changelog

## Unreleased

### Added — Project and statement (tracer)
- Rails 8.1 application (SQLite, Tailwind, importmap, Hotwire), run locally with no sign-in, and local CI via `bin/ci` (rubocop, bundler-audit, importmap audit, brakeman, unit/integration and system tests).
- Projects: list, create and view a project with its documents.
- Documents (`ResearchDocument`): create, view and edit a document whose statement is Markdown with LaTeX math. A blank statement is rejected.
- Statement rendering: Markdown (with GFM tables, strikethrough and autolinks) is rendered on the server, and inline `$…$`, single-line `$$…$$` and multiline `$$` block math is typeset in the browser. Invalid LaTeX shows an inline error while the rest of the statement still renders. Raw HTML and `javascript:` links in a statement are neutralised.
- Live preview in the new and edit forms: the statement is re-rendered as you type, through the same server renderer. A failed preview request says so instead of leaving a stale preview.
- Math favicon (a sigma on blue).

### Fixed
- Math no longer turns into garbled text when Turbo restores a page from its cache (for example, after the Back button).
- The preview endpoint no longer fails with a server error on a malformed `statement` parameter.

### Removed
- Unused generator gems `jbuilder` and `image_processing` (this also removes the libvips warning printed by every `bin/rails` command).

### Dependencies
- `commonmarker` gem: server-side Markdown rendering. Its `math_dollars` and `math_dollars_block` extensions mark math as `<span|div data-math-style="inline|display">`, so Markdown never mangles LaTeX (`_`, `\\`, `*`), and `unsafe: false` drops raw HTML. Output is additionally passed through Rails `sanitize` with an explicit allowlist that keeps `data-math-style`.
- KaTeX 0.19.1, vendored (JS pinned with importmap in `vendor/javascript/katex.js`; `katex.min.css` and fonts in `vendor/assets/stylesheets/katex/`): typesets the math spans in the browser with no CDN or network access at runtime.
