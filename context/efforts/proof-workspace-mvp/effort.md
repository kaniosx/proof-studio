---
effort_id: proof-workspace-mvp
title: Proof Studio MVP — single-user proof workspace with AI assistance
status: scoped
created: 2026-12-01
updated: 2026-12-01
archived_at: null
---

## Goal
Deliver a usable single-user proof workspace: the Owner, running the app locally without any sign-in, creates a project and a research document with a LaTeX statement, authors a proof as ordered, autosaved steps, inspects prior revisions, and requests contextual AI hints and structured AI proof reviews. Reviews are tied to the exact revision they analysed, are flagged as stale when the proof changes, never modify the proof silently, and never claim formal verification. Success is the MVP acceptance criteria in `docs/MVP_SCOPE.md`; out-of-scope items there (collaboration, Lean, CAS, branching, proof graphs, full AI-generated proofs) stay out.

## Notes
Source material (product docs, not dx- briefs): `docs/PRODUCT_VISION.md`, `docs/MVP_SCOPE.md`, `docs/ROADMAP.md` (Phases 0–2), `docs/DOMAIN_MODEL.md`, `docs/ARCHITECTURE.md`, `docs/AI_DESIGN.md`. The proposed stack (Rails 8, PostgreSQL, Hotwire, Tailwind, KaTeX, Solid Queue) is stated there as non-binding.
