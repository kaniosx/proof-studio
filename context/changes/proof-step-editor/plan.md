# Plan: Proof step editor

## Approach
Each ResearchDocument gets exactly one `Proof`, created automatically. The Proof holds ordered `ProofStep`s. The document page shows the proof as an always-editable list. Each step has a textarea for Markdown + LaTeX content, an optional step-type select, and a rendered preview underneath. A per-step Stimulus `autosave` controller sends a `PATCH` about 800 ms after typing stops. The response is the step's rendered content, using the same `render_statement` helper and `_statement` partial as Slice 1, so one request both saves the step and refreshes the preview. Each step shows its own status: "Saving…", "Saved" or "Not saved". "Add step" appends a blank step through a Turbo Stream. Delete removes a step through a Turbo Stream. Steps are reordered by drag-and-drop using vendored SortableJS. A drop sends the complete ordered id list to one reorder endpoint, which rewrites the positions to 1..n in a transaction.

The Proof entity is introduced now, not in Slice 3, so that revisions (Slices 3 and 5) and reviews attach to the Proof without moving steps later. Supporting several proofs per document can be added later without a data change.

Reuse from: `context/archive/2026-12-01-project-and-statement/plan.md`, specifically the rendering path (`render_statement`, the `_statement` partial with `data-controller="math"`), the debounce-and-abort fetch pattern from `statement_preview_controller.js`, and the KaTeX `data-math-source` fix.

## Data model
Two new tables plus a backfill for existing documents. The change is additive: no existing column is renamed, retyped or dropped.

- `proofs`: `research_document_id` integer FK NOT NULL with a **unique** index and `on_delete: :cascade`, plus timestamps. Title and status from DOMAIN_MODEL are deferred until a caller needs them.
- `proof_steps`: `proof_id` integer FK NOT NULL with an index and `on_delete: :cascade`; `position` integer NOT NULL; `content` text NOT NULL with default `""`; `step_type` string NULL; timestamps. The composite index on `[proof_id, position]` is **not unique**, because a unique index would make rewriting positions in SQLite awkward (it would need temporary negative values). Ordering is always `ORDER BY position, id`.
- Associations:
  - `ResearchDocument has_one :proof, dependent: :destroy` with `after_create :create_proof!`.
  - `Proof belongs_to :research_document` and `has_many :steps, -> { order(:position, :id) }, class_name: "ProofStep", dependent: :destroy`.
  - `ProofStep belongs_to :proof`.
- `step_type` is a string-backed `enum` with `validate: { allow_nil: true }` and the values from MVP_SCOPE §4: `assumption claim calculation justification conclusion`. Nil means "untyped".
- `content` may be blank. A newly added step is empty, and autosaving a half-cleared step must not fail. Reviews in Slice 3 decide how to handle blank steps.
- New steps get `position = (max position in the proof) + 1`. A delete leaves a gap, which is harmless. A reorder renumbers 1..n.
- **Backfill**: in the `create_proofs` migration, an `INSERT INTO proofs (research_document_id, created_at, updated_at) SELECT id, …` creates one Proof for every existing document. Old and new code do not run side by side, because this is a single local app with a single process restart.

## API & contracts
These are new endpoints, all additive. Their only caller is the app's own Stimulus controllers and forms. No existing route changes.

- `POST /proofs/:proof_id/steps` creates a blank step at the end and responds with a Turbo Stream that appends the `proof_steps/_step` partial to `#proof_steps`.
- `PATCH /proofs/:proof_id/steps/:id` takes params `proof_step[content]` and `proof_step[step_type]`, with either one optional.
  - 200: the rendered `_statement` fragment for the saved content.
  - 422: an invalid `step_type`. The body holds the error messages and nothing is saved.
  - 404: the step does not belong to this proof.
- `DELETE /proofs/:proof_id/steps/:id` responds with a Turbo Stream that removes `#proof_step_<id>`.
- `PATCH /proofs/:proof_id/steps/reorder` takes `step_ids[]`, the complete new order.
  - 204: positions were rewritten to 1..n in one transaction.
  - 422: the submitted id set does not equal the proof's current step id set (for example, a step was added or deleted in another tab). The client then shows "Order not saved — reload".
- Routes: `resources :proofs, only: [] { resources :steps, controller: "proof_steps", only: %i[create update destroy] { patch :reorder, on: :collection } }`. The proof id is enough to scope the routes, so they are not nested under projects (shallow).

## Failure modes & reversibility
- **Migrations** (`create_proofs` with the backfill, `create_proof_steps`) on SQLite. Each runs in a transaction, so a failure leaves the schema at the last completed migration and the run can be repeated. Undo with `bin/rails db:rollback STEP=2`, which drops both tables. The `down` of the backfill is the table drop. Rolling back is safe only while losing steps is acceptable. Once the Owner has written real proofs, the undo path is a new forward migration, never a rollback.
- **Autosave request fails** (server down, 5xx, network error). The step shows "Not saved", the textarea keeps its text, and the next keystroke or the step's "Retry" button sends the current value again. Every save sends the full field values, so saves are idempotent and retrying is always safe. With unsaved changes, `beforeunload` and `turbo:before-visit` warn before leaving the page.
- **Out-of-order saves**: each step allows at most one request in flight. A change made during a save is queued and sent once the save finishes, so an older request can never overwrite newer content on the server.
- **Stale CSRF token (422 from the CSRF check)** shows "Not saved — reload the page", following the Slice 1 preview pattern.
- **Reorder conflicts** (the id set does not match) return 422, and the list is not saved. The Owner reloads the page. Reorder and content saves write disjoint columns (`position` vs. `content`/`step_type`), so they cannot clobber each other.
- **Deleting a step while its save is in flight**: the late `PATCH` gets a 404. The controller has already disconnected because its element was removed, so the 404 is ignored.

## Assumptions
- **Step types follow MVP_SCOPE §4** (`assumption, claim, calculation, justification, conclusion`), not DOMAIN_MODEL's slightly different list. MVP_SCOPE is the acceptance-level document.
- **No step `label` and no step hierarchy.** DOMAIN_MODEL marks the label as optional and defers hierarchy to future scope (frame: out of scope).
- **New steps are only appended at the end.** Drag-and-drop puts them anywhere, so there is no "insert after" button.
- **Delete asks for confirmation** through Turbo's `data-turbo-confirm`. A browser confirm dialog is acceptable in this local app. There is no undo, because revision history (Slice 5) covers recovery.
- **The autosave debounce is 800 ms.** The preview updates from the save response, so it lags typing slightly more than the 300 ms statement preview. A second preview request per keystroke is not worth the extra traffic.
- **`render_statement` and the `_statement` partial are reused for step content unchanged.** They are not renamed, because the name is slightly off for steps but renaming would only churn Slice 1 code and tests. Revisit if a third caller appears.
- **No revisions are created in this slice.** Snapshots belong to Slice 3/5.
- **SortableJS is vendored via `bin/importmap pin sortablejs`** at an exact version that is at least two weeks old. It runs offline like KaTeX.
- **Drag-and-drop system tests** use Capybara's `drag_to` on the handle. If that proves flaky with SortableJS, the system test drives the reorder through the endpoint, and the drag gesture moves to a manual agent-runnable check.
- **Testing**: Minitest (model, integration and system tests with headless Chrome) already exists from Slice 1. Effort user case #3 is asserted per phase.

## Standards to apply
- [ ] coding-style / Naming consistency: use the Rails conventions `Proof`, `ProofStep`, `ProofStepsController`, `proof_steps/_step`, and Stimulus `autosave_controller.js` and `sortable_controller.js`.
- [ ] coding-style / Focused functions: the autosave controller handles debounce, queueing and status, and nothing else. Reordering lives in its own controller.
- [ ] coding-style / No dead code: no unused scaffold actions (`index`, `show`, `new` and `edit` for steps are not generated).
- [ ] conventions / Predictable structure: Rails defaults. Reorder logic is a model method (`Proof#reorder_steps!(ids)`), not a service object.
- [ ] conventions / Minimal dependencies: SortableJS is the only new dependency. Record why in the changelog.
- [ ] conventions / Changelog: add a "Proof step editor" entry to `CHANGELOG.md`.
- [ ] minimal-implementation: no generic "autosave form" abstraction beyond the one Stimulus controller the steps use, and no Proof title or status fields.

## Priors & gotchas
- **Lesson: `sanitize` strips `data-*` attributes.** Step content goes through the existing `render_statement`, which already allowlists `data-math-style`, so no second sanitiser is added. A helper or integration test asserts that a step's math span keeps `data-math-style`.
- **Lesson: Stimulus controllers that overwrite their element must not read input from it.** Step previews reuse the `math` controller, which keeps its source in `data-math-source`. The autosave controller replaces only the preview output target, never the textarea. A system test visits a document with steps, navigates away, comes back with `go_back`, and asserts that the math in the step previews is unchanged.
- **Handoff gotcha: commonmarker raises on non-UTF-8 input such as `nil.to_s`.** `render_statement` already returns `""` for blank input. New steps start as `""`, which is covered.
- **Handoff:** the Slice 1 preview controller's AbortController alone does not stop server-side ordering problems. That is why autosave queues saves instead of aborting them (see Failure modes).
- **From the effort frame:** reach review (Slice 3) early. Keep this slice to steps, types and order, with no extra polish.

## Phases
### Phase 1: Proof + add and autosave a step (tracer)
Depends on: none
- Migrations `create_proofs` (with backfill) and `create_proof_steps`, the `Proof` and `ProofStep` models with associations and the `step_type` enum, and `ResearchDocument after_create :create_proof!`.
- Routes and `ProofStepsController#create` and `#update`.
- A "Proof" section on the document page: the step list (`proof_steps/_step` with a textarea, a rendered `_statement` preview and a status line) and an "Add step" button (Turbo Stream append).
- An `autosave_controller.js` that debounces, PATCHes, swaps the preview from the response and shows "Saving…", "Saved" or "Not saved". This phase covers the basic path; queueing and leave warnings come in Phase 4.
- Happy path: add a step, type `$a+b$`, see "Saved" and rendered math, reload, and the content persists. Negative path: a PATCH with an invalid `step_type` returns 422 and saves nothing.
- Tests: `test/models/proof_test.rb`, `test/models/proof_step_test.rb`, `test/models/research_document_test.rb` (a proof is created on create), `test/integration/proof_steps_flow_test.rb`, `test/system/proof_step_editor_test.rb`.

### Phase 2: Step types + delete
Depends on: 1
- A step-type select (blank option "—" plus the five types) in each step. The autosave controller saves it together with the content. A typed step shows its type as a small badge or label next to the select.
- A delete button with `data-turbo-confirm`, a `destroy` action and a Turbo Stream remove.
- Tests: `test/integration/proof_steps_flow_test.rb` (setting a type, an invalid type rejected, delete, a step of another proof gives 404), `test/system/proof_step_editor_test.rb` (choosing a type autosaves and persists across a reload; deleting removes the step).

### Phase 3: Drag-and-drop reorder
Depends on: 2 (changes dependencies, so it is serial)
- Vendor SortableJS through importmap. A `sortable_controller.js` on `#proof_steps` with a drag handle on each step sends `PATCH reorder` with the full id list on drop and shows "Order not saved — reload" on failure.
- `Proof#reorder_steps!(ids)` validates the id set and rewrites positions 1..n in a transaction.
- Tests: `test/models/proof_test.rb` (reorder rewrites positions; a mismatched id set raises and leaves positions unchanged), `test/integration/proof_steps_flow_test.rb` (204 and 422 for reorder), `test/system/proof_step_editor_test.rb` (dragging a step changes the order, which persists across a reload).

### Phase 4: Autosave hardening
Depends on: 3
- At most one save in flight per step, with the latest value queued and sent after the current save finishes.
- After a failed save, a "Retry" button appears and typing again also retries.
- A stale CSRF token shows "Not saved — reload the page".
- `beforeunload` and `turbo:before-visit` warn while any step has unsaved or failed changes.
- The `go_back` system test from the Turbo-cache lesson.
- A `CHANGELOG.md` entry, and a full `bin/ci` run.
- Tests: `test/system/proof_step_editor_test.rb` (typing quickly yields the final content after a reload; a simulated failed save shows "Not saved" and Retry recovers; `go_back` keeps the math in step previews intact), `test/helpers/statement_rendering_helper_test.rb` (step-style content keeps `data-math-style`, already covered there, extended only if needed).

## Progress
> `- [ ]` pending, `- [x]` done. Append ` — <short-sha>` when a step lands in a commit.

### Phase 1: Proof + add and autosave a step (tracer)
#### Automated
- [ ] 1.1 `bin/rails db:migrate` applies cleanly, existing documents each get exactly one Proof, and `db:rollback STEP=2` reverts it
- [ ] 1.2 Model tests pass: `test/models/proof_test.rb`, `test/models/proof_step_test.rb`, `test/models/research_document_test.rb`
- [ ] 1.3 Integration tests pass: creating a step appends a blank step at the end; a PATCH saves the content and returns rendered math; a PATCH with an invalid `step_type` returns 422 and persists nothing (`test/integration/proof_steps_flow_test.rb`)
- [ ] 1.4 System test passes: add a step, type `$a+b$`, see "Saved" and KaTeX output, reload, and the content persists (`test/system/proof_step_editor_test.rb`)
#### Manual
- [ ] 1.5 (agent-runnable) With `bin/dev` running, add two steps to a document in the browser, type math, watch the status go from Saving… to Saved, and reload to confirm both persisted

### Phase 2: Step types + delete
#### Automated
- [ ] 2.1 Integration tests pass: setting a type, an invalid type rejected, delete removes the step, and a step of another proof returns 404 (`test/integration/proof_steps_flow_test.rb`)
- [ ] 2.2 System tests pass: a type selection autosaves and persists; delete removes the step from the list and the database (`test/system/proof_step_editor_test.rb`)
#### Manual
- [ ] 2.3 (agent-runnable) In the browser, set each of the five types on steps, clear one back to "—", delete a step, and reload to confirm

### Phase 3: Drag-and-drop reorder
#### Automated
- [ ] 3.1 Model tests pass: `reorder_steps!` rewrites positions 1..n; a mismatched id set leaves positions unchanged (`test/models/proof_test.rb`)
- [ ] 3.2 Integration tests pass: reorder returns 204 and the new order persists; a mismatched id set returns 422 (`test/integration/proof_steps_flow_test.rb`)
- [ ] 3.3 System test passes: dragging a step to a new place persists across a reload (`test/system/proof_step_editor_test.rb`)
- [ ] 3.4 `bin/importmap audit` reports no vulnerabilities for the pinned SortableJS
#### Manual
- [ ] 3.5 (agent-runnable) In the browser, drag the last of three steps to the top, reload, and confirm the order; the network log shows no request to a CDN
- [ ] 3.6 (user-only) Dragging feels right: handle discoverable, drop target clear

### Phase 4: Autosave hardening
#### Automated
- [ ] 4.1 System test passes: rapid typing across several debounce windows ends with the final text persisted (`test/system/proof_step_editor_test.rb`)
- [ ] 4.2 System test passes: a failed save (server error stubbed) shows "Not saved" and Retry, and Retry saves the content (`test/system/proof_step_editor_test.rb`)
- [ ] 4.3 System test passes: visit a document with math steps, navigate away, `go_back`, and the step math is unchanged (`test/system/proof_step_editor_test.rb`)
- [ ] 4.4 Full suite green via `bin/ci`
#### Manual
- [ ] 4.5 (agent-runnable) In the browser, stop the server while typing, confirm "Not saved" and a leave-page warning, restart the server, click Retry, and confirm "Saved"
- [ ] 4.6 (user-only) Writing a real multi-step proof feels smooth: status is visible but not distracting
