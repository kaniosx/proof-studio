# Proof Studio

AI-assisted mathematical reasoning workspace. Product and design docs live in [`docs/`](docs/README.md).

Runs locally for a single user (no sign-in). Rails 8.1, SQLite, Hotwire, Tailwind, KaTeX.

## Setup

```sh
bin/setup   # install gems, prepare the database
bin/dev     # app on http://localhost:3000 with the Tailwind watcher
```

## Checks

```sh
bin/ci      # rubocop, security audits, brakeman, unit/integration and system tests
```

System tests need Google Chrome. The gem and importmap audits need network access.
