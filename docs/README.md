# Proof Studio

**AI-assisted mathematical reasoning workspace.**

Proof Studio helps mathematicians construct, analyze, explore, and organize mathematical proofs. AI acts as a critical collaborator: it offers hints, reviews reasoning, suggests alternative approaches, and helps identify potential gaps—without claiming correctness unless a separate formal verification process supports that claim.

## Product principle

> AI assists. The mathematician decides.

## Documentation

- [Product Vision](PRODUCT_VISION.md)
- [MVP Scope](MVP_SCOPE.md)
- [Domain Model](DOMAIN_MODEL.md)
- [Architecture](ARCHITECTURE.md)
- [AI Design](AI_DESIGN.md)
- [Roadmap](ROADMAP.md)

## Initial MVP

1. Projects
2. Mathematical statements
3. Proof editor with LaTeX rendering
4. Structured proof steps
5. AI hints
6. AI proof review
7. Revision history
8. Autosave

## Proposed stack

- Ruby on Rails 8
- PostgreSQL
- Hotwire (Turbo + Stimulus)
- Tailwind CSS
- KaTeX
- Active Job + Solid Queue
- LLM provider abstraction

The stack is a starting proposal, not a binding implementation decision.
