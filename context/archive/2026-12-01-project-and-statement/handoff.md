# Handoff — project-and-statement

## Phase 1
- The app module was renamed from `ProjectAndStatement` (`rails new .` named it after the worktree folder) to `ProofStudio` in `config/application.rb`; the layout title is "Proof Studio".
- Rails 8.1 `rails new` created no system-test scaffold. `test/application_system_test_case.rb` (headless Chrome) was added, and the `Tests: System` step is enabled in `config/ci.rb`. The `gh signoff` block was removed.
- commonmarker 3.0.0 output: `$x^2$` gives `<span data-math-style="inline">`, single-line `$$x$$` gives `<span data-math-style="display">`, and a multiline `$$` block with `math_dollars_block` gives `<div data-math-style="display">`. **Phase 2 must add `div` to the sanitize tag allowlist.**
- Passing `extension:` to commonmarker turns off the GFM defaults (tables, strikethrough, autolink) unless they are enabled explicitly. `img` and code-block `class` are not on the allowlist, so both are stripped. Revisit only if needed.
- Sanitize (F2 from the plan review) already sits in Phase 1's `StatementRenderingHelper#render_statement`, with `attributes: %w[data-math-style href title]`.
- KaTeX 0.19.1: the JS is vendored via importmap (`vendor/javascript/katex.js`), and the CSS and 60 font files from the same dist are in `vendor/assets/stylesheets/katex/`, served through Propshaft.
- Removed generator leftovers: `.github/`, PWA views and routes, mailers and their tests, `ApplicationJob`, `hello_controller.js`.
- `bin/ci` includes `bundler-audit` and `importmap audit`, which need the network, so CI may fail offline.
- Every `bin/rails` call prints a harmless VIPS/openslide warning from the system libvips.

## Phase 2
- Two layers neutralise HTML: commonmarker (`unsafe: false`) removes raw HTML (leaving `<!-- raw HTML omitted -->`) and blanks `javascript:` hrefs to `href=""`, then sanitize strips those comments and every attribute that is not on the allowlist.
- Text inside math is entity-escaped (`&lt;`, `&gt;`, `&amp;`), and the Stimulus controller passes `element.textContent` to KaTeX, which decodes it back to the literal characters. **Never switch it to `innerHTML`.**
- A bare `&` in inline math is a KaTeX error (the alignment character outside an environment). That is correct LaTeX behaviour, and the error shows inline.
- `div` is on the tag allowlist only for `math_dollars_block` output. Only `data-math-style`, `href` and `title` are allowed attributes, so an allowed `div` cannot carry anything dangerous.

## Between Phase 2 and Phase 3
- The Owner decided the UI is English only (2026-12-01). The layout now declares `<html lang="en">`; this is uncommitted and goes into the Phase 3 commit. All new UI strings stay English, while user content (statements) may be in any language.
- `bin/dev` exits immediately when started without a TTY (`!` in Claude Code, background), because `tailwindcss:watch` quits on closed stdin. Using `tailwindcss:watch[always]` in `Procfile.dev` would fix it. It is not in the plan and has not been applied.

## Phase 3
- Preview endpoint: `POST /projects/:project_id/research_documents/preview` (collection route) takes `params[:statement]` and returns the `_statement` partial without the layout. It saves nothing.
- KaTeX re-renders because the `_statement` fragment carries `data-controller="math"`, and Stimulus connects a fresh `math` controller when the fragment is inserted. There is still one KaTeX call and one rendering partial for the show page, the edit form's initial preview and the endpoint.
- The preview controller waits 300 ms after typing stops and cancels a request still in flight (`AbortController`), so a stale response never overwrites a newer one.
- **Gotcha:** `nil.to_s` is a US-ASCII `""`, and commonmarker raises on non-UTF-8 input. `render_statement` returns `"".html_safe` for blank input. This was found because the new form (nil statement) crashed. Any future caller passing possibly-nil text to commonmarker must guard against it or force UTF-8.

## Review fixes
- `jbuilder` and `image_processing` were removed (review F7), which also removed the VIPS/openslide warning that every `bin/rails` call printed.
- The Solid* gems (Queue, Cache, Cable) and their config are kept deliberately: Solid Queue is planned for async AI requests in later slices, and the production config references all three.
- The `math` controller stores the TeX source in `data-math-source` on first render (review F1), because Turbo's cache restores already-rendered KaTeX.
- The renderer enables GFM `table`, `strikethrough` and `autolink` explicitly, since passing `extension:` replaces commonmarker's defaults (review F6).

## Second review fixes
- The `bin/dev` TTY issue noted above was fixed in `a0cc2af` (`tailwindcss:watch[always]` in `Procfile.dev`), a separate commit outside this change.
- `config/application.rb` requires frameworks explicitly instead of `rails/all`. Active Storage, Action Mailer, Action Text and Action Mailbox are not loaded, and `config/storage.yml` is gone. Add them back with their railtie require when a slice actually needs them.
- The preview shows "Preview unavailable (network error)" when the server is unreachable, and "Reload the page to retry" on a 422 (stale CSRF token).
