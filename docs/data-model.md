# Data model

The tenancy and facility part of the schema. Business data (SKUs, order lines, labour logs, layouts and process maps) hangs off projects and sites the same way, always under a tenant.

```mermaid
erDiagram
  user ||--o{ membership : has
  tenant ||--o{ membership : grants
  tenant ||--o{ company : "partners of"
  company ||--o{ membership : "shipper staff"
  tenant ||--o{ code : "common codes"
  tenant ||--o{ audit_log : records

  tenant ||--o{ facility : owns
  facility ||--o{ facility_level : "floors (outline, columns, docks)"
  facility_level ||--o{ zone : contains
  company |o--o{ zone : "dedicated to"
  code ||--o{ zone : purpose

  company ||--o{ contract : "shipper of"
  facility ||--o{ contract : "for"
  contract ||--o{ contract_zone : covers
  zone ||--o{ contract_zone : "covered by"

  tenant ||--o{ project : owns
  project ||--o{ site : has

  membership {
    text role "admin | designer | viewer | shipper_member"
    text status "active | disabled"
  }
  contract {
    date starts_on "inclusive"
    date ends_on "inclusive"
    text write_level "view | submit | direct"
  }
  zone {
    text code "unique per facility"
    timestamp deleted_at "hidden, never deleted"
  }
```

## Design rules

| Rule | Why |
| --- | --- |
| Every business table has `tenant_id`, and children reference `(tenant_id, parent_id)` | A bug in a query can't link rows across tenants |
| `contract_zone` carries `facility_id` and references both sides with it | A contract can only cover zones of its own facility |
| Zones are hidden (`deleted_at`), never deleted | Contracts and history keep pointing at them |
| A contract's shipper and facility can't change (trigger) | Changing who or where means a new contract with its own audit trail |
| Protecting keys are deferred | A tenant can be deleted in one cascading statement |
| Common codes keep a fixed code with names per language | Data stays stable while labels are translated |
| Tenant settings carry the time zone | "Contracts in force today" follows the tenant's calendar |
