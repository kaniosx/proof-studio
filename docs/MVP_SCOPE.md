# MVP Scope

## Goal

Deliver a usable single-user proof workspace where a mathematician can create a statement, author a structured proof, and request contextual AI assistance.

## MVP features

### 1. Authentication
- Sign up, sign in, sign out.
- User-owned data isolation.

### 2. Projects
- Create, rename, archive projects.
- Project description and optional subject tags.
- Project dashboard listing documents.

### 3. Mathematical documents
- Create a document with a title and mathematical statement.
- Statement and proof content support LaTeX notation.
- Basic Markdown support.
- Render equations in preview.

### 4. Proof editor
- Proof represented as ordered steps.
- Add, edit, delete, reorder steps.
- Each step supports text and mathematical notation.
- Autosave with clear save status.
- A step can optionally be marked as assumption, claim, calculation, justification, or conclusion.

### 5. AI Hint
- Ask for a hint at graduated levels.
- Hint levels should avoid immediately revealing a complete proof.
- AI receives relevant statement, assumptions, proof context, and hint level.
- User can save a hint into their notes if desired.

### 6. AI Proof Review
- Review whole proof or selected step.
- Identify possible gaps, invalid implications, missing assumptions, notation ambiguity, and edge cases.
- Provide issue location, explanation, severity, and a suggested next step.
- Reviews are saved and tied to the proof revision.
- Never claim formal verification.

### 7. Revision history
- Save snapshots for significant proof changes.
- Allow users to view earlier revisions.
- MVP may allow restore by creating a new revision from an old snapshot.

## Explicitly out of scope

- Real-time collaborative editing
- Public problem marketplace
- Social network or community
- Lean integration / formal verification
- CAS / symbolic computation engine
- Automatic theorem proving
- Proof graph visualization
- AI-generated full proofs as a core workflow
- Mobile-native application

## MVP acceptance criteria

- A user can create a project and mathematical document.
- A document can contain a statement and a proof with multiple ordered steps.
- Mathematical notation renders correctly in preview.
- Changes persist and autosave.
- AI hint requests are scoped to the current document and proof context.
- AI proof review returns structured feedback.
- Review results can be revisited and clearly identify the revision they analyzed.
- Users can inspect prior revisions.
- AI suggestions are not silently inserted into the proof.
