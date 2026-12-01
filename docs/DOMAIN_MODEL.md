# Domain Model

## Overview

The MVP uses a simple relational model. Avoid premature abstraction and introduce new entities only when a clear use case emerges.

## Entities

### User
Owns projects and associated research content.

### Project
A personal workspace grouping mathematical documents.

Attributes:
- name
- description
- archived_at (optional)

Relationships:
- belongs to User
- has many ResearchDocuments

### ResearchDocument
Represents a problem, theorem, proposition, conjecture, or mathematical investigation.

Attributes:
- title
- statement (rich text / Markdown with LaTeX)
- description (optional)
- subject (optional)
- status (draft, active, completed, archived)

Relationships:
- belongs to Project
- has many Proofs

### Proof
A specific approach to proving a ResearchDocument's statement.

Attributes:
- title (optional)
- status (draft, in_progress, completed, abandoned)
- version number or revision association

Relationships:
- belongs to ResearchDocument
- has many ProofSteps
- has many ProofRevisions
- has many AIAnalyses

### ProofStep
An ordered unit of reasoning.

Attributes:
- position
- content
- step_type (free-form initially or enum: argument, assumption, lemma, calculation, conclusion)
- optional label

Relationships:
- belongs to Proof
- optional parent step (defer hierarchy until needed)

### ProofRevision
Immutable snapshot of a proof at a point in time.

Attributes:
- revision_number
- snapshot (structured JSON)
- created_at
- change_summary (optional)

Relationships:
- belongs to Proof

### AIAnalysis
Persisted AI result associated with a proof revision.

Attributes:
- analysis_type (hint, review, explanation)
- scope (whole_proof, selected_step)
- request_context (structured JSON)
- result (structured JSON)
- provider/model metadata (optional)
- created_at

Relationships:
- belongs to Proof
- belongs to ProofRevision
- optionally belongs to ProofStep

## Relationships (simplified)

User 1—N Projects
Project 1—N ResearchDocuments
ResearchDocument 1—N Proofs
Proof 1—N ProofSteps
Proof 1—N ProofRevisions
ProofRevision 1—N AIAnalyses

## Proof step ordering

Use a position field and explicit reordering. Keep steps linear in the MVP. Tree/branch structures are future scope.

## Data ownership

All user-owned records must be scoped through ownership associations. Authorization must be enforced server-side, not only in UI navigation.

## AI review traceability

An analysis must reference the exact revision (or an immutable snapshot/hash) that was sent to the AI. If the proof changes after review, the UI should indicate that the result is based on an older revision.
