# Plan: Project and statement (tracer)

## Approach
Create the Rails application and take one path through every layer: the Owner creates a Project, adds a ResearchDocument with a Markdown + LaTeX statement, and sees the statement rendered as math. Statements are stored as source text. Markdown is rendered on the server with commonmarker (`unsafe: false`, so raw HTML and dangerous links are dropped) and then passed through Rails `sanitize` with an explicit tag list and `attributes: %w[data-math-style href title]`, because the default allowlist strips the `data-math-style` marker that math rendering depends on. Commonmarker's dollar-math extension (`math_dollars: true, math_dollars_block: true`, the latter for multiline `$$` blocks) turns `$…$` / `$$…$$` into marked spans, so Markdown never mangles LaTeX (`_`, `\\`, `*`). A Stimulus controller then renders those spans with vendored KaTeX in the browser (`throwOnError: false`), so invalid LaTeX shows an inline error instead of breaking the page. A live preview while editing reuses the same server renderer, so there is one rendering path.

## Data model
Additive only, on a fresh database. No existing rows, so no data migration and no old/new code coexistence concern.

- `projects`: `name` string NOT NULL, `description` text NULL, timestamps.
- `research_documents`: `project_id` FK NOT NULL (index, `on_delete: :cascade`), `title` string NOT NULL, `statement` text NOT NULL (Markdown + LaTeX source), `description` text NULL, timestamps.
- Associations: `Project has_many :research_documents, dependent: :destroy`; `ResearchDocument belongs_to :project`.
- Validations: Project `name` present; ResearchDocument `title` and `statement` present (blank = whitespace-only rejected).
- Rendered HTML is never stored; it is derived on each request from the source.

## Failure modes & reversibility
- **Migrations** (two create-table migrations on SQLite): applied in one `db:migrate`. A failure leaves the schema at the last completed migration and the run can be repeated. Undo with `bin/rails db:rollback STEP=2`. This is safe even after real use only if losing that data is acceptable; once real proofs exist, undo is a new forward migration, never a rollback.
- **Rendering**: invalid LaTeX is caught by KaTeX (`throwOnError: false`) and shown inline. Malformed Markdown cannot fail, because commonmarker renders any input. Raw HTML in a statement is stripped by the sanitizer, so stored content can never inject script.
- **No external calls at runtime**: KaTeX JS, CSS and fonts are vendored into the app, so the app works offline.

## Assumptions
- **Stack from `docs/ARCHITECTURE.md`**: Rails (current stable on the installed Ruby 4.0), Hotwire, Tailwind, importmap (no Node build step), and SQLite as chosen in the interview. Solid Queue is not needed until AI slices.
- **The app runs natively** (`bin/dev`), not in Docker. It is local-only and SQLite needs no services.
- **The repository was created before Phase 1** (`git init` on `main`, initial commit `71c84e7` with `docs/` and `context/`), because `/dx-implement` needs git before any phase runs. Phase 1 then generated the app with `--skip-git` so the existing `.gitignore` was kept. Other in-run deviations are recorded in `handoff.md`. "CI" from ROADMAP Phase 0 means the `bin/ci` / `config/ci.rb` that Rails 8.1 generates (tests + rubocop + brakeman), run locally. There is no remote to run hosted CI.
- **The model is named `ResearchDocument`** (per DOMAIN_MODEL) but labelled "Document" in the UI.
- **Deferred to later slices**: document `status`/`subject`, project archive/rename/tags/dashboard polish (Slice 6). Deleting documents and projects is not in this slice; a project needs only a plain list and a show page listing its documents for navigation.
- **Markdown via `commonmarker`** with the math extension from Phase 1 on. If its output shape differs from expectations, adapt the Stimulus selector rather than adding a second parser.
- **Testing uses the Rails default Minitest setup** that `rails new` creates (model, integration and system tests). System tests (headless Chrome) cover anything that needs KaTeX to run in a browser. The repo has no test setup yet; it is created by the app generator as part of the foundation this slice owns.

## Standards to apply
- [ ] coding-style / Naming consistency: follow Rails conventions (`ResearchDocument`, `research_documents_controller`, nested routes under projects).
- [ ] coding-style / No dead code: remove generator leftovers that nothing uses (unused scaffold views, jobs, mailers).
- [ ] conventions / Predictable structure: stay with Rails defaults and add no `services/` folder until a real caller needs it.
- [ ] conventions / Env vars over secrets: no secrets exist in this slice; keep `config/master.key` out of git (Rails ignores it by default, verify).
- [ ] conventions / Minimal dependencies: only `commonmarker` and vendored KaTeX are added beyond the Rails defaults. Note why in the changelog.
- [ ] conventions / Changelog: create `CHANGELOG.md` with an entry for this slice.
- [ ] minimal-implementation: no renderer abstraction or service objects. A small helper or PORO that renders Markdown is enough, since only one caller pair exists (show and preview).

## Priors & gotchas
- No lessons recorded yet.
- **From the effort frame**: the roadmap must reach AI review early. Keep this slice thin, so polish requests go to Slice 6, not here.

## Phases
### Phase 1: App foundation + create project and document (tracer)
Depends on: none
- ~~`git init`~~ (done before Phase 1; see Assumptions).
- `rails new` with SQLite, Tailwind and importmap; use the generated `bin/ci` / `config/ci.rb` (tests, rubocop, brakeman), trimming steps that don't apply, such as a remote signoff step.
- Create Project and ResearchDocument with their migrations, validations and nested routes.
- Pages: list projects, create a project, project page with its documents, create a document, document page showing the statement.
- Render the statement through commonmarker with `math_dollars` (`unsafe: false`), then Rails `sanitize` with the explicit allowlist (moved here from Phase 2 per plan-review F2), and a Stimulus controller that renders `[data-math-style]` spans with KaTeX (inline case only for now). This is the final rendering path, which Phase 2 hardens rather than replaces.
- Vendor KaTeX: pin the JS with importmap, and copy `dist/katex.min.css` and `dist/fonts/` from the same pinned version into `vendor/` (served by Propshaft, relative font URLs intact). Link the stylesheet in the layout.
- Happy path: create a project, create a document with `$x^2$`, and see rendered math. Negative path: a blank statement is rejected with a visible error and nothing is saved.
- Tests: `test/models/project_test.rb`, `test/models/research_document_test.rb`, `test/integration/research_documents_flow_test.rb`, `test/system/statement_rendering_test.rb`.

### Phase 2: Harden Markdown + math rendering
Depends on: 1
- Harden the Phase 1 rendering path; do not replace it. Enable `math_dollars_block` alongside `math_dollars`, keep raw HTML off, and sanitise the output with an explicit tag/attribute allowlist that keeps `data-math-style`.
- The Stimulus controller also renders display math (single-line `$$…$$` and multiline `$$` blocks) from the commonmarker spans.
- Invalid LaTeX shows the KaTeX inline error while the rest of the statement still renders.
- `<script>` or raw HTML in a statement is neutralised.
- Tests: `test/helpers/statement_rendering_helper_test.rb` (Markdown, math spans, `_`/`\\` preserved in math, `data-math-style` survives sanitising, HTML stripped), `test/system/statement_rendering_test.rb` (display math including a multiline `$$` block, invalid LaTeX error, script not executed).

### Phase 3: Edit with live preview
Depends on: 2
- Editing a document's title and statement.
- A preview pane in the new and edit forms that updates as the Owner types (debounced), rendered by the same server renderer through a preview endpoint and then KaTeX.
- The edit form is also rejected on a blank statement.
- Tests: `test/integration/research_documents_flow_test.rb` (edit + preview endpoint), `test/system/statement_preview_test.rb`.

### Phase 4: Math favicon (follow-up requested by the Owner)
Depends on: 3
- Replace the generated Rails icons (`public/icon.svg`, `public/icon.png`) with a math mark: a white sigma (Σ), drawn as a stroked path rather than text, on a rounded blue-600 square. The PNG is rendered from the SVG at 512×512. The layout's existing `<link rel="icon">` tags stay as they are.
- Tests: none (static assets); verified by serving the files.

## Progress
> `- [ ]` pending, `- [x]` done. Append ` — <short-sha>` when a step lands in a commit.

### Phase 1: App foundation + create project and document (tracer)
#### Automated
- [x] 1.1 `bin/rails db:migrate` applies cleanly on a fresh SQLite database and `db:rollback STEP=2` reverts it — d5a0c7c
- [x] 1.2 Model tests pass: `test/models/project_test.rb`, `test/models/research_document_test.rb` — d5a0c7c
- [x] 1.3 Integration test passes: create project → create document; blank statement rejected and nothing persisted (`test/integration/research_documents_flow_test.rb`) — d5a0c7c
- [x] 1.4 System test passes: `$x^2$` renders as KaTeX markup (`test/system/statement_rendering_test.rb`) — d5a0c7c
- [x] 1.5 `bin/ci` runs (tests, rubocop, brakeman) green — d5a0c7c
#### Manual
- [x] 1.6 (agent-runnable) `bin/dev` starts; in a browser, create a project and a document and see rendered math — d5a0c7c
- [x] 1.7 (agent-runnable) `git status` shows `config/master.key` ignored and no secrets tracked — d5a0c7c
- [x] 1.8 (agent-runnable) The browser network log on a document page shows no 404s for KaTeX CSS or fonts — d5a0c7c

### Phase 2: Harden Markdown + math rendering
#### Automated
- [x] 2.1 Helper tests pass: Markdown rendered, math spans emitted, `_` and `\\` intact inside math, `data-math-style` survives sanitising, raw HTML stripped (`test/helpers/statement_rendering_helper_test.rb`) — 05c00fb
- [x] 2.2 System tests pass: display math renders, single-line `$$…$$` and a multiline `$$` block; invalid LaTeX shows inline error while the rest renders; injected `<script>` does not execute (`test/system/statement_rendering_test.rb`) — 05c00fb
#### Manual
- [x] 2.3 (agent-runnable) Statement with mixed Markdown, inline and display math renders correctly in the browser — 05c00fb
- [x] 2.4 (user-only) Rendered math looks right typographically (fonts load, sizing, spacing) — ticked on say-so

### Phase 3: Edit with live preview
#### Automated
- [x] 3.1 Integration tests pass: edit updates the document; blank statement on edit rejected; preview endpoint returns rendered HTML (`test/integration/research_documents_flow_test.rb`) — 48ee984
- [x] 3.2 System test passes: typing in the statement field updates the preview with rendered math (`test/system/statement_preview_test.rb`) — 48ee984
- [x] 3.3 Full suite green via `bin/ci` — 48ee984
#### Manual
- [x] 3.4 (agent-runnable) Live preview updates while typing in the browser without page reload — 48ee984
- [x] 3.5 (user-only) Preview responsiveness feels acceptable while writing a real statement — ticked on say-so

### Phase 4: Math favicon (follow-up requested by the Owner)
#### Automated
- [x] 4.1 `/icon.svg` and `/icon.png` are served with 200 and the expected content types; the PNG is 512×512 — 4096f18
#### Manual
- [x] 4.2 (user-only) The favicon reads well in the browser tab — ticked on say-so
