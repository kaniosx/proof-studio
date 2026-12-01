# AI Design

## Philosophy

AI is an assistant for mathematical exploration, not an authority. It can suggest, critique, explain, and brainstorm. It must not imply that a proof is formally verified unless an independent formal verification system has actually checked it.

## MVP AI capabilities

### Hint mode
Generate progressive hints based on:
- statement
- assumptions
- current proof progress
- user-selected hint level

Hint ladder:
1. Directional nudge
2. Relevant concept or strategy
3. More concrete next step

Avoid revealing a complete proof unless explicitly requested (full-solution mode is not MVP).

### Proof review
Review either:
- whole proof
- selected proof step

Check for:
- missing justification
- invalid inference
- circular reasoning
- unstated assumptions
- misuse of definitions or theorem
- edge cases
- notation ambiguity
- mismatch between assumptions and conclusion

## Context assembly

Include only relevant context:
- statement
- assumptions
- proof steps before and after the selected step (when applicable)
- selected step
- user-selected review scope
- known references/lemmas in the document (later)

Avoid sending unrelated project documents by default.

## Output contract (review)

Use structured output with fields similar to:

```json
{
  "status": "looks_valid | potential_gap | incorrect | unclear",
  "summary": "Brief overall assessment",
  "issues": [
    {
      "type": "missing_justification | invalid_inference | unstated_assumption | edge_case | notation",
      "step_reference": "optional step identifier",
      "severity": "low | medium | high",
      "explanation": "Reasoning",
      "suggested_next_step": "Optional guidance"
    }
  ],
  "strengths": [],
  "questions": []
}
```

The application should validate this output before displaying it.

## Trust labels

- AI suggestion
- Potential issue
- User reviewed
- Formally verified (reserved for actual formal verification)

Do not use the label `verified` for ordinary LLM responses.

## UX rules

- AI output never silently modifies a proof.
- Users explicitly accept/copy a suggestion.
- Show which revision was analyzed.
- If the proof changed since the review, show a stale-review indicator.
- Allow users to report a poor AI analysis (later).

## Prompting

Prompts should:
- define the role and scope
- ask for careful mathematical reasoning
- distinguish certainty from speculation
- prohibit inventing references or theorem names
- request concise, actionable feedback
- require structured output
- remind the model that numerical evidence is not proof

## Evaluation (future)

Build a small benchmark of proof-review examples, including:
- correct proofs
- proofs with subtle gaps
- incorrect proofs
- incomplete proofs
- ambiguous statements

Measure helpfulness, issue precision, false-positive rate, and whether the model incorrectly claims correctness.
