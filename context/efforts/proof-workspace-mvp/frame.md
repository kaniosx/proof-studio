# Frame — proof-workspace-mvp

## The real problem
General-purpose AI chat has no persistent proof structure and confidently presents flawed reasoning, so there is no trustworthy way to get critical feedback on a proof that is tied to the exact version that was reviewed.

The core value is **critical, revision-bound AI review**. The structured workspace (documents, ordered steps, revisions) exists mainly to give that review precise, stable context.

## Who / what it affects
- **The Owner only.** The MVP is a personal tool run locally: no accounts, no sign-in, no second user and no public launch (decided in this interview and at roadmap time; the docs assumed a multi-user product with authentication).
- **Systems:** a new greenfield application (no code yet) and one external LLM provider behind an application-owned adapter.

## User cases
Headline flows for slicing. This is a sketch, not an exhaustive list. All were confirmed in this interview; the source column shows where each one is documented.

| # | Trigger | Outcome | Source |
|---|---|---|---|
| 1 | Owner creates, renames or archives a Project | Project dashboard listing its documents | MVP_SCOPE §2 |
| 2 | Owner creates a document with a LaTeX/Markdown statement | Rendered math preview | MVP_SCOPE §3 |
| 3 | Owner adds, edits, deletes, reorders and types proof steps | Ordered proof, autosaved with visible save status | MVP_SCOPE §4 |
| 4 | Owner requests a review of the whole proof or a selected step | Structured issues (location, severity, explanation, next step) bound to a revision; never labelled "verified" | MVP_SCOPE §6, AI_DESIGN |
| 5 | Owner edits the proof after a review | The review is flagged stale and shows which revision it analysed | AI_DESIGN, DOMAIN_MODEL |
| 6 | Owner revisits an old review | The review together with the revision it analysed | MVP_SCOPE acceptance criteria |
| 7 | Owner asks for a Hint at level 1–3 | A nudge without the full proof; the Owner can pin it in the analysis history | MVP_SCOPE §5, AI_DESIGN; "pin, not notes" settled here |
| 8 | Owner browses the revision history and restores an old revision | Snapshot view; a restore creates a new revision | MVP_SCOPE §7 |
| 9 | Owner takes over an AI suggestion | Only through an explicit copy or accept; AI never edits the proof itself | AI_DESIGN UX rules |
| 10 | An AI call times out, errors or returns a malformed response | A visible failed status and a retry option | ARCHITECTURE Reliability |

## Alternatives considered
- **Review-first slim MVP** (statement, steps, revisions and review only; hints, step types, archiving and tags deferred). This is the fastest route to the core value, but the Owner chose the full documented scope.
- **Minimal "paste proof, get review"** (no step editor, no projects). This is the cheapest way to validate the idea, but it gives up the structural advantage over plain chat, which is the problem itself.
- **Use existing tools** (chat AI + Overleaf/notes). This is the status quo the problem statement rejects: no persistent structure and no revision-bound review.
- **Chosen: the full feature set from `docs/MVP_SCOPE.md`, with authentication dropped entirely (the app runs locally only).**

Caveats from the adversarial pass (non-blocking):
- The full scope delays the moment the core value (review) can be tried. **The roadmap should reach a working review early**, before the polish-type slices (archiving, tags, step types, restore).
- Review quality is the product, yet evaluation is "future" in AI_DESIGN. Without even a handful of known-good and known-flawed sample proofs, there is no way to tell whether reviews are useful. Consider a small manual check set alongside the review slice.

## Out of scope
- Everything in MVP_SCOPE "Explicitly out of scope": real-time collaboration, public marketplace or community, Lean/formal verification, CAS, automatic theorem proving, proof graph visualization, AI-generated full proofs, mobile-native app.
- Authentication of any kind (sign-in, accounts), since the app runs locally only. Revisit if it is ever hosted.
- Multi-user concerns: sign-up, per-user data isolation beyond the Owner, rate limiting and cost controls for a public launch.
- A separate notes concept; a saved Hint is a pinned AI Analysis.
- Proof branching and step hierarchy (ROADMAP Phase 4); revision comparison and keyboard-first editing (Phase 3).
