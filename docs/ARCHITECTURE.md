# Architecture

## Approach

Start with a modular Rails monolith. Keep domain boundaries understandable without creating a separate service for each feature.

## Proposed stack

- Ruby (supported current stable version chosen during setup)
- Ruby on Rails 8
- PostgreSQL
- Hotwire: Turbo and Stimulus
- Tailwind CSS
- KaTeX for math rendering
- Active Job with Solid Queue for asynchronous AI requests
- LLM provider adapter behind an application-owned interface

## Main application areas

- Accounts
- Projects
- Research Documents
- Proof Editor
- AI Assistance
- Revision History

## Request flow: AI review

1. User requests review of a proof or selected step.
2. Controller validates authorization and request parameters.
3. Application service creates a pending AIAnalysis.
4. Job is enqueued.
5. Context builder assembles the statement, assumptions, proof steps, selected scope, and revision snapshot.
6. Provider adapter sends the prompt and schema request.
7. Response is parsed and validated.
8. Analysis is persisted.
9. UI updates through Turbo polling or an appropriate job-status pattern.

## Suggested folder organization

```text
app/
  models/
  controllers/
  services/
    ai/
      context_builder.rb
      proof_review.rb
      hint_generator.rb
      response_parser.rb
      providers/
  jobs/
    ai_analysis_job.rb
  policies/
  components/
```

Treat this as a suggestion. Use Rails conventions and avoid introducing folders without a concrete need.

## AI provider abstraction

Create an application-level interface so prompt logic and product behavior are not tied to one vendor.

Conceptual interface:

- `generate_review(context:, options:)`
- `generate_hint(context:, level:)`

The provider should return a normalized response. Provider-specific API details belong inside adapters.

## Security and privacy

- Keep API keys server-side.
- Apply ownership authorization to every project/document/proof request.
- Do not expose internal prompts, secrets, or provider credentials to clients.
- Minimize data sent to AI providers; send only context needed for the request.
- Make AI usage clear to users.
- Avoid logging full proof contents or sensitive data by default.
- Consider rate limits and cost controls before public launch.

## Reliability

- AI requests should be asynchronous.
- Persist request status (queued, processing, completed, failed).
- Handle timeouts, retries, malformed responses, and provider errors.
- Store enough metadata to troubleshoot without unnecessarily retaining sensitive prompt content.

## Rendering

- Store source math, not only rendered HTML.
- Render LaTeX with KaTeX.
- Sanitize HTML and restrict allowed Markdown features.
- Never treat AI-generated content as trusted HTML.
