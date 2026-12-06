# Stackyard

**Live demo: [stackyard-seven.vercel.app](https://stackyard-seven.vercel.app)**. Open *Explore the demo workspace* and pick a role (admin, designer, viewer or shipper) to sign in.

Stackyard is a **multi-tenant digital twin and design studio for 3PL warehouses and factories**. It turns raw order lines into storage decisions: analyse how SKUs move, size the racking, lay out a distribution centre in an interactive 3D studio, and give each shipper (the 3PL's client) a view limited to what their contract covers.

> Portfolio project. Every company, site and dataset in it is fictional.
>
> **The application source is private.** This repository describes what the product does and how it is built. Source access for a hiring review is available on request.

## What you can try in the demo

| Area | What it does |
| --- | --- |
| Movement analysis | ABC classification by units or by order lines, Pareto curve, units × lines matrix, CSV export |
| Layout studio | 3D rack editor with drag, undo/redo, validation and an automatic rack-field generator |
| Slotting | Assigns SKUs to rack positions to cut travel, compared against a naive baseline, shown as a 3D slot plan |
| Productivity | Labour rates per process against industry reference rates, weekly trend, site comparison |
| Process maps | Flow editor with ASME step types, critical path, value-added ratio and immutable version history |
| Data | Projects and sites, validated all-or-nothing CSV import, export and templates |
| Facilities | Warehouses and factories with their floor plan (outline, column grid, dock doors) and zones |
| Contracts | Shipper contracts with a period, a write level and the zones they cover |
| Shipper view | A shipper's staff see only their contracts in force today and the zones those cover |
| Admin | Members and invitations, partner companies, common codes in English and Korean, audit log |

The UI is fully available in **English and Korean** (`/en/…`, `/ko/…`).

### Screenshots

All data shown is fictional demo data.

| | |
| --- | --- |
| <img src="screenshots/01-landing.png" alt="Landing page" width="420"><br>Landing page | <img src="screenshots/02-dashboard.png" alt="Workspace overview (admin)" width="420"><br>Workspace overview (admin) |
| <img src="screenshots/03-analysis.png" alt="Movement analysis: ABC classes and Pareto curve" width="420"><br>Movement analysis: ABC classes and Pareto curve | <img src="screenshots/04-studio.png" alt="Layout studio: 3D rack layout" width="420"><br>Layout studio: 3D rack layout |
| <img src="screenshots/05-slotting.png" alt="Slotting result: travel per pick against the baseline" width="420"><br>Slotting result: travel per pick against the baseline | <img src="screenshots/06-process-map.png" alt="Process map with the critical path" width="420"><br>Process map with the critical path |
| <img src="screenshots/07-facility.png" alt="Facility floor plan: outline, column grid, dock doors" width="420"><br>Facility floor plan: outline, column grid, dock doors | <img src="screenshots/08-contracts.png" alt="Shipper contracts and the zones they cover" width="420"><br>Shipper contracts and the zones they cover |
| <img src="screenshots/09-shipper.png" alt="Shipper view: only their own contracts in force" width="420"><br>Shipper view: only their own contracts in force |   |

### Roles

| Role | Can do |
| --- | --- |
| Admin | Everything, plus members, partner companies, common codes and shipper contracts |
| Designer | Edit the workspace: projects, data, layouts, process maps, facilities and zones |
| Viewer | Read-only workspace; edit controls are hidden and the server refuses writes |
| Shipper | Only their own contracts in force and the zones those cover |

Signing in as each role in turn shows the same data cut four different ways.

## Engineering highlights

- **Tenant-owned data.** Data belongs to the customer company, not to a user. Every request re-reads the membership from the database, so a role change or a revoked membership takes effect on the next request.
- **Isolation in the schema, not just the queries.** Child tables carry composite foreign keys `(tenant_id, parent_id)`, so a row can't point at another tenant's data even if application code has a bug. Contracts and zones are tied to their facility the same way.
- **Shipper scope as a tested data-layer rule.** Shipper members read only through one module: their contracts in force today (judged in the tenant's time zone, both ends inclusive), those facilities, and visible contracted zones, sent without any key that would reveal other shippers. Access stops the moment a contract ends, with no batch job.
- **Real 404s under streaming.** With React Server Components streaming, the status is fixed at 200 before a page can call `notFound()`. A proxy check (one indexed query) answers missing or foreign detail pages with a true 404 before anything streams.
- **Security by default.** No public sign-up (invitation links only, hashed single-use tokens), demo accounts locked down by an endpoint allowlist, database-backed rate limiting shared across serverless instances, a strict Content Security Policy, CSV formula-injection guards and open-redirect protection.
- **A demo that heals itself.** Visitors can change anything. A scheduled job rebuilds the demo tenant every night in two steps (staging, then one atomic switch-over), so the workspace is never half-empty.
- **Database tests on real migrations.** 200+ tests, many of them run against an in-memory Postgres (PGlite) with the production migrations applied: tenant isolation, scope rules, cascades, triggers, the auth guards and the nightly reset.

More in [docs/architecture.md](docs/architecture.md) and [docs/data-model.md](docs/data-model.md).

## Stack

| Layer | Choice |
| --- | --- |
| Framework | Next.js 16 (App Router, Cache Components) · React 19 · TypeScript |
| UI | Tailwind CSS v4 · shadcn/ui (Radix) · Recharts |
| 3D | three.js · React Three Fiber · drei |
| Diagrams | React Flow |
| Data | PostgreSQL with Drizzle ORM: Neon in production, embedded PGlite locally and in tests |
| Auth | Better Auth |
| Validation | zod |
| Tests | Vitest (unit + database tests) |
| CI / hosting | GitHub Actions · Vercel |

## Roadmap

- [x] Movement analysis, layout studio, slotting, productivity, process maps, data management
- [x] English and Korean UI
- [x] Nightly demo reset, production deployment
- [x] Tenants and roles: four roles, invitation links, admin screens, audit log
- [x] Facilities, contracts and shipper scope
- [ ] Shipper-level SKU, order and stock data; structured SOPs
- [ ] Projects with stages, tasks and deliverables
- [ ] Rack catalogue and configurator, price lists
- [ ] Layout v2 with quotes and supplier comparison; GLB, DXF and PDF export
- [ ] Routing, optimisation and a live digital twin
