# Architecture

How Stackyard is put together, at the level of decisions rather than code.

## Request flow

```mermaid
flowchart LR
  B[Browser] --> P[proxy]
  P -- bare URL --> L[locale redirect /en or /ko]
  P -- no session --> Login[login]
  P -- detail URL --> C{"one indexed query:<br/>item exists and the user<br/>has a membership in its tenant?"}
  C -- no --> NF[real 404]
  C -- yes --> Page[server component page]
  Page --> S["requireMember() / requirePermission()"]
  S --> D[tenant-scoped data layer]
  D --> DB[(PostgreSQL)]
```

- **The proxy is an early answer, not the guard.** Pages still load everything through the tenant-scoped data layer, and server actions check permissions themselves.
- **Scope on every request.** The membership is read from the database each time, not cached in the session. The session remembers which tenant is active; if that membership is gone, the oldest active one is used, and a user with none lands on a no-access page.
- **One permission matrix.** Actions such as `facility.edit` or `contract.manage` map to roles in one place. Pages call `requirePermission(action)`, which renders a 403 for anything else. Shipper members are sent to their own pages for every tenant-wide action.

## Tenancy

```mermaid
flowchart TB
  U[user] -->|membership: role| T[tenant]
  T --> Co[companies: shipper / supplier / installer]
  T --> F[facilities] --> Z[zones]
  T --> Ct[contracts] --> Z
  Ct --> Co
  T --> Pr[projects] --> Si[sites] --> Data[SKUs, orders, layouts, process maps]
```

- A **tenant** is the customer company (a 3PL or a manufacturer). People join it through a **membership** with one role. One user can belong to several tenants and switch between them.
- **Shipper members** belong to a company with the shipper role. Their membership points at that company, and every read they make goes through the shipper scope below.
- Every change made in the admin screens, to facilities or to contracts is written to an **audit log** in the same atomic write.

## Shipper scope

A shipper member sees:

1. only their own company's contracts **in force today**, where both the start and end day count and "today" is the tenant's calendar date in its configured time zone;
2. only the facilities of those contracts, including the shared building elements (outline, columns, docks);
3. only the visible zones those contracts cover, returned **without** the key that marks a zone as dedicated to a shipper.

Because the rule is evaluated on read, access ends the moment a contract ends. No batch job runs. The rules were written as tests first, against a real Postgres.

Contract rules enforced on write:

- the counterparty must be a company with the shipper role;
- two contracts of the same shipper and facility can't overlap in time, so exactly one decides the write level on any day;
- a zone dedicated to one shipper can only join that shipper's contracts;
- hidden zones can't be added, but zones a contract already covers may stay;
- the shipper and facility of a contract never change, which a database trigger enforces.

## Not-found pages under streaming

With Cache Components, the prerendered shell streams first and fixes the HTTP status at 200, so a `notFound()` inside the page only swaps the UI. For detail URLs (a project, layout, process map or facility), the proxy runs one indexed query before anything streams: does the item exist, and does the session's user hold an active membership in its tenant? If not, the request is rewritten to a catch-all route whose `notFound()` runs at prerender time and keeps a real 404. A shipper's facility URL is checked against a contract in force, computed in SQL in the tenant's time zone.

## Data integrity

- **Composite tenant keys.** Each parent has `UNIQUE (tenant_id, id)`, and children reference `(tenant_id, parent_id)`. Zones are pinned to their facility, and contract–zone links carry the facility too, so a contract can't cover a zone of another building.
- **Deferred protecting keys.** Keys that protect against deleting referenced rows are `DEFERRABLE INITIALLY DEFERRED`, so deleting a whole tenant in one cascading statement doesn't trip over intermediate states.
- **Immutable versions.** Published versions (process maps today, layouts later) are protected by a trigger, not by convention.
- **All-or-nothing writes.** Imports and multi-row changes run as one batch (a transaction on Neon's HTTP driver, a transaction on PGlite).

## Security

- No public sign-up. Accounts come from invitation links whose tokens are stored only as SHA-256 hashes, work once and expire after 7 days.
- The public demo accounts can sign in and out and nothing else. This is an allowlist of auth endpoints, so endpoints added by future library versions are refused too.
- Rate limits for sign-in, demo login and invitations are kept in the database, so every serverless instance shares the counters.
- A strict Content Security Policy (own origin only, no `eval`, `frame-ancestors 'none'`) and the usual hardening headers.
- Post-login redirects must stay on the site's origin.
- CSV exports neutralise formula prefixes, and imports strip the guard again so files round-trip.
- Malformed percent-encoded URLs get a plain 404 instead of a router crash.

## The public demo

- Four demo accounts, one per role, share one demo tenant.
- Every night a scheduled job rebuilds it. First, one atomic step restores the tenant's records: memberships, companies, codes, facilities and contracts, with contract dates set around the day of the reset so the shipper always has one contract in force and one that has ended. Then about 80,000 rows of sample data are staged out of sight and swapped in with a single atomic switch-over.
- Every non-demo account is purged every three days.
- Preview deployments never write to the production database.

## Internationalisation

- Locale-prefixed routes (`/en`, `/ko`), each prerendered with its own `<html lang>`, canonical URL and `hreflang` alternates.
- Typed dictionaries: the Korean dictionary must satisfy the English one's type, so a missing key fails the type check.
- Server actions return error codes, never text. The client maps them to the current language.
- Numbers and dates go through `Intl` per locale.

## Testing and CI

- **Unit tests** cover the pure logic: analysis, layout generation, slotting, productivity, process-map analysis, CSV parsing and validation.
- **Database tests** start an in-memory PGlite, apply the real migrations and check what unit tests can't: tenant isolation, composite keys, triggers, cascades, scope rules, auth guards, rate-limit counting under concurrency and the nightly reset.
- **CI** runs tests, lint, type check and a production build on every pull request.
