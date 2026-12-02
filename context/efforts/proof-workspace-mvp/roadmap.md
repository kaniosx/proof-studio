# Roadmap — proof-workspace-mvp

Order: dependency first, then risk first. The frame requires reaching a working AI review early, so the polish slices come last.

## Roadmap
> A slice is **done** when its child change is archived (`archived_at` set) —
> derived by scanning the child, never a hand-checked box.

### Slice 1: Project and statement (tracer)
- change: project-and-statement
- why: tracer bullet through the whole local stack. The Owner creates a Project and a document whose LaTeX/Markdown statement renders as math. Negative test: an empty statement is rejected and invalid LaTeX shows an error instead of breaking the page. App foundation (Rails, PostgreSQL, CI, layout) is a phase of this slice.
- next: `/dx-new proof-workspace-mvp 1`
### Slice 2: Proof step editor
- change: proof-step-editor
- why: needs a document (Slice 1). Ordered steps (add, edit, delete, reorder) with autosave and visible save status; step types are folded in as a phase. Review has nothing to assess without it.
- next: `/dx-new proof-workspace-mvp 2`
### Slice 3: Proof review
- change: proof-review
- why: needs steps (Slice 2) and tests the riskiest assumption, review quality, as early as possible. Async review of the whole proof or a selected step, with validated structured output bound to a revision snapshot taken at request time. Folded-in phases: stale indicator, failure and retry, revisiting past reviews, explicit copy of a suggestion (AI never edits the proof), and a small manual set of correct and flawed sample proofs.
- next: `/dx-new proof-workspace-mvp 3`
### Slice 4: Proof hints
- change: proof-hints
- why: reuses the AI pipeline from Slice 3. Hints at levels 1–3 that never reveal the full proof; the Owner can pin a Hint in the analysis history.
- next: `/dx-new proof-workspace-mvp 4`
### Slice 5: Revision history
- change: revision-history
- why: builds on the revision model introduced in Slice 3. Snapshots on significant changes, browsing past revisions, and restore as a new revision.
- next: `/dx-new proof-workspace-mvp 5`
### Slice 6: Project organisation
- change: project-organisation
- why: needs only Slice 1 but is the lowest-risk polish, so it comes last: rename and archive projects, subject tags, project dashboard.
- next: `/dx-new proof-workspace-mvp 6`
### Slice 7: Publish to GitHub
- change: publish-to-github
- why: needs only Slice 1 and carries no product risk, so it has no fixed place in the order and can be pulled forward at any time; doing it early gives an off-machine backup. The repo currently has no remote. Create the GitHub repository and push `main`, check that no secrets are committed (`config/master.key` stays ignored), and run `bin/ci` in GitHub Actions (the generated `.github/` was removed in Slice 1). Open decision: public or private repository.
- next: `/dx-new proof-workspace-mvp 7`
