# Review: implementation — project-and-statement

## Verdicts
- Plan-Drift: PASS
- Safety: WARNING
- Patterns: PASS
- Standards: WARNING

## Findings

### F1 — A network error leaves the stale preview in place and throws an unhandled rejection [Safety: Consider]
- **Location:** `app/javascript/controllers/statement_preview_controller.js:36-37`
- **Detail:** The previous review's F4 fix handles non-OK HTTP responses only. A probe system test that stubbed `window.fetch` to reject with `TypeError('Failed to fetch')` and then typed new text left the old preview on screen with no notice. The `catch` re-throws everything except `AbortError`, so the error also surfaces as an unhandled promise rejection. Additionally, after a 422 (expired CSRF token), "Keep typing to retry" can never succeed without a page reload, because the meta-tag token does not change.
- **Why it matters:** for a local app the most likely failure is a stopped or restarting `bin/dev`, which is a network error, not an HTTP status. That is exactly the case where a stale preview looks current.
- **Fix:** in `catch`, return on `AbortError` and otherwise call `this.showUnavailable("network error")`. For a 422, word the message as "reload the page" instead of "keep typing".
- **Resolution:** FIXED

### F2 — `rails/all` still loads frameworks whose leftovers were removed [Standards: Consider]
- **Location:** `config/application.rb:3`; `config/storage.yml`; `active_storage` / `action_mailer` settings in `config/environments/{development,test,production}.rb`
- **Detail:** Phase 1 deleted `app/mailers` and the review removed `image_processing`. However, `require "rails/all"` still boots ActionMailer, ActiveStorage, ActionText and ActionMailbox. Nothing in `app/`, `lib/` or `test/` uses them, and none of their tables exist. Standards: coding-style / No dead code, and minimal-implementation / Unused code is debt. Plan checklist: "remove generator leftovers that nothing uses".
- **Why it matters:** this cleanup stopped halfway. The app boots four unused frameworks and carries their config, which suggests to a reader that uploads and mail exist.
- **Fix:** replace `rails/all` with explicit requires (`active_record`, `action_controller`, `action_view`, `active_job`, `action_cable`, `rails/test_unit`), then drop `storage.yml` and the related environment lines. Alternatively, record in `handoff.md` that they are kept on purpose (as was done for the Solid* gems).
- **Resolution:** FIXED

### F3 — `handoff.md` still lists the `bin/dev` TTY fix as not applied [Plan-Drift: Consider]
- **Location:** `context/changes/project-and-statement/handoff.md` ("Between Phase 2 and Phase 3")
- **Detail:** the note says `tailwindcss:watch[always]` "is not in the plan and has not been applied". It was later applied in `a0cc2af`, a separate commit outside this change.
- **Why it matters:** the record of this change contradicts the repo.
- **Fix:** append a line saying it was fixed in `a0cc2af`, outside this change.
- **Resolution:** FIXED

## Reviewed
- Previous F1 (math controller vs Turbo cache) — HOLDS: renders from `data-math-source`; a `go_back` system test covers it; preview-pane back navigation also checked.
- Previous F2 (show renders `_statement`) — HOLDS: show, form preview and the preview endpoint all go through `_statement.html.erb`.
- Previous F3 (preview non-string param) — HOLDS: arrays and hashes are treated as `""`; covered by an integration test.
- Previous F4 (preview error message) — HOLDS for HTTP errors; network errors are new finding F1.
- Previous F5 (CHANGELOG) — HOLDS.
- Previous F6 (GFM) — HOLDS: `del` and `align` open no injection (raw `<del onclick>` is stripped, `align` is inert, and `javascript:`/`vbscript:`/`data:` links become `href=""`, including autolinks).
- Previous F7 (generator leftovers) — HOLDS for the gems, locale and README; the frameworks are new finding F2.
- Previous F8 (plan text) — HOLDS in the working tree (`context/` files are uncommitted by design).
