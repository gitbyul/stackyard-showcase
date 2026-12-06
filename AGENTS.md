# AGENTS.md

Guidance for AI coding agents (and people) working in this repository.

## What this repository is

The public showcase of **Stackyard**, a multi-tenant digital twin and design studio for 3PL warehouses and factories. It holds documentation and screenshots only. The application itself lives in a separate, private repository, and its live demo is at https://stackyard-seven.vercel.app.

## Layout

```
README.md               product overview, demo roles, screenshot gallery, stack, roadmap
docs/architecture.md    request flow, tenancy, shipper scope, 404 handling, security, testing
docs/data-model.md      ER diagram of the tenancy and facility schema, design rules
screenshots/            PNG captures of the live demo (1440x900, English UI)
scripts/                repository checks (see below)
```

## Writing rules

- **No application source.** Never copy code, file paths or identifiers of internals from the private application. Describe what it does and why, at the level of design decisions.
- **Fictional data only.** Every company, person, site and dataset shown is fictional. Screenshots come from the public demo workspace.
- **No secrets or private details.** No credentials, tokens, connection strings, internal hostnames, local paths or personal notes.
- **Public roadmap only.** Describe plans as they appear in the README roadmap; don't add unannounced details.
- English, plain and concise. Diagrams use Mermaid so GitHub renders them.
- Screenshots: PNG, 1440x900 desktop viewport, English UI, referenced from the README with alt text.

## Checks

Run the hidden Unicode character check on Markdown files before committing:

```sh
sh scripts/check-invisible-chars.sh README.md AGENTS.md CLAUDE.md docs/*.md
```

## Commits and pull requests

- Conventional Commits in English: `<type>(<scope>): <subject>`, a header of 72 characters or fewer, no trailing period. Types: `feat fix refactor perf style test docs build ci chore revert`. Most changes here are `docs`.
- No AI co-author trailers (`Co-Authored-By` lines for AI tools).
- Work on a branch and open a pull request; `main` is never force-pushed.
