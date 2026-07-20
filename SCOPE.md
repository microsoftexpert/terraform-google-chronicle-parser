# SCOPE.md — terraform-google-chronicle-parser

## Design intent

A Google SecOps (Chronicle) custom log parser — normalizes raw logs of a given `logtype` into
Chronicle's UDM schema. Standalone module: `google_chronicle_parser.this` is the sole resource.
Authored either via raw CBN config text (`cbn`) or a structured, UI-equivalent field-extractor
builder (`low_code`) — confirmed independent, alternative authoring styles via the resource's own
live doc examples (each example uses only one, never both).

## In scope

- `google_chronicle_parser.this` (keystone, standalone — `low_code.field_extractors` is a nested
  block on the same resource, not a separate child resource).

## Out of scope / consumed by id

None — this is a leaf module. `logtype` is a caller-supplied literal referencing a Chronicle-side
log type catalog entry, not another module's output.

## Consumes

None.

## 🔑 Required IAM Roles

- `roles/chronicle.admin` — same family-wide role as every other Chronicle module.

## ☁️ GCP Prerequisites

- `chronicle.googleapis.com` enabled.
- A Chronicle (Google SecOps) instance must already be activated for the target project.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `id` | Terraform-internal id | None |
| `name` | Full resource name | None |
| `parser` | Server-generated parser ID | None |
| `type` | Computed: CUSTOM or PREBUILT | None |
| `state` | Computed: ACTIVE or INACTIVE | None |
| `release_stage` | Computed release lifecycle stage | None |
| `validation_stage` | Computed validation lifecycle stage | None |
| `validation_report` | Computed validation report text | None |
| `creator` | Computed creator metadata | None |
| `changelogs` | Computed changelog entries | None |

No `self_link`.

## Provider gotchas

- **`cbn` and `low_code.log` both want BASE64-ENCODED content** — confirmed via the resource's
  own live doc examples. Wrap raw config/log text in `base64encode(...)`.
- **`cbn` and `low_code` are NOT confirmed mutually exclusive by the docs** — each live example
  uses only one, but no argument reference states they cannot coexist. This module models both
  as independent optional inputs and documents (rather than enforces) picking one, since the
  house standard reserves `validation{}` for closed value sets the type system can't express, not
  for unconfirmed API-level constraints.
- **`version_info.auto_upgrade_disabled` is required within its object** — if a caller sets
  `version_info` at all, they must supply `auto_upgrade_disabled` explicitly; every other field
  in that block is computed.
- **`deletion_policy` follows the standard 3-value Chronicle enum** (`DELETE`/`ABANDON`/
  `PREVENT`) — unlike `google_chronicle_rule`'s richer 5-value enum.
- **No `labels`, no `self_link`** — family-wide facts.

## Design decisions

- Standalone module — `low_code.field_extractors` is modeled as a nested block on the keystone
  resource, not a separate child resource, since the provider itself represents it that way.
- `deletion_policy` defaults to `"PREVENT"` — house extension, since an accidentally destroyed
  custom parser silently stops normalizing that log type's ingested data.
