# ☁️ Google Cloud **Chronicle Parser** Terraform Module

> Provisions a Google SecOps (Chronicle) custom log parser, targeting `hashicorp/google ~> 7.0`.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.12.0-7B42BC)
![Provider](https://img.shields.io/badge/google-~%3E7.0-4285F4)
![Module](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Type](https://img.shields.io/badge/type-standalone-8957E5)
![Resources](https://img.shields.io/badge/resources-1-2E7D32)
![Posture](https://img.shields.io/badge/posture-plan--only-174EA6)

---

## 🧩 Overview

- Creates exactly one `google_chronicle_parser` resource — normalizes raw logs of a given
 `logtype` into Chronicle's UDM schema.
- **Two independent authoring styles**, confirmed via the resource's own live doc examples: raw
 CBN config text (`cbn`) or a structured, UI-equivalent field-extractor builder (`low_code`).
 Each example uses only one — the docs do not confirm mutual exclusivity, so this module exposes
 both without enforcing a choice.
- **`cbn` and `low_code.log` both want BASE64-ENCODED content** — confirmed via the resource's
 own live doc examples.

> 💡 **Why it matters:** Custom parsers determine whether a log source's data becomes usable UDM
> events at all — modeling parser definitions as code keeps normalization logic reviewable and
> versioned, whether authored as raw config or via the structured field-extractor builder.

---

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules actively maintained and continually improving. Thank you for being part of the community!

---

## 🗺️ Where this fits

```mermaid
flowchart LR
 THIS["terraform-google-chronicle-parser<br/>(this module — standalone)"]:::thismodule
 EXT["Chronicle log ingestion pipeline<br/>(feeds of the matching logtype)"]:::ext

 EXT -.->|"normalizes raw logs of matching logtype"| THIS

 classDef thismodule fill:#4285F4,color:#FFFFFF,stroke:#174EA6,stroke-width:1px;
 classDef ext fill:#F1F3F4,color:#202124,stroke:#5F6368,stroke-width:1px;
```

Validated via the Mermaid Chart MCP (`valid: true`).

---

## 🧬 What this builds

```mermaid
flowchart TB
 subgraph Inputs
 LT["var.logtype"]
 CBN["var.cbn (base64)"]
 LC["var.low_code<br/>(field_extractors)"]
 VI["var.version_info"]
 end

 KEYSTONE["google_chronicle_parser.this"]:::keystone

 subgraph Outputs
 ID["id / name / parser"]
 ST["state / release_stage /<br/>validation_stage"]
 end

 LT --> KEYSTONE
 CBN --> KEYSTONE
 LC --> KEYSTONE
 VI --> KEYSTONE

 KEYSTONE --> ID
 KEYSTONE --> ST

 classDef keystone fill:#174EA6,color:#FFFFFF,stroke:#174EA6,stroke-width:1px;
```

Validated via the Mermaid Chart MCP (`valid: true`).

**Resource inventory:** `google_chronicle_parser.this` (1 resource).

---

## ✅ Provider / Versions

| Component | Requirement |
|---|---|
| Terraform | `>= 1.12.0` |
| `hashicorp/google` | `~> 7.0` (resolved v7.39.0 during authoring) |
| Provider block | None — the caller configures `google` |

**Schema notes that bite:**
- **`cbn`/`low_code.log` require base64-encoded content** — confirmed via the resource's own live
 doc examples; wrap raw text in `base64encode(...)`.
- **`cbn` and `low_code` are not confirmed mutually exclusive by the docs** — pick one per the
 live examples' convention; this module does not enforce it.
- **`version_info.auto_upgrade_disabled` is required within its object** if `version_info` is set
 at all — every other field in that block is computed.
- **`deletion_policy` follows the standard 3-value Chronicle enum**, unlike `google_chronicle_rule`'s
 richer 5-value enum.
- **No `labels`, no `self_link`** — family-wide facts.

---

## 🔑 Required IAM Roles

- `roles/chronicle.admin` — same family-wide role as every other Chronicle module.

---

## ☁️ GCP Prerequisites

- `chronicle.googleapis.com` enabled.
- A Chronicle (Google SecOps) instance must already be activated for the target project.

---

## 📁 Module Structure

```
terraform-google-chronicle-parser/
├── providers.tf
├── variables.tf # instance, location, logtype, cbn, low_code, validated_on_empty_logs,
│ # validation_skipped, version_info, deletion_policy, timeouts
├── main.tf # google_chronicle_parser.this
├── outputs.tf # id, name, parser, type, state, release_stage, validation_stage,
│ # validation_report, creator, changelogs
├── README.md
├── SCOPE.md
└── examples/
 └── basic/
```

---

## ⚙️ Quick Start

```hcl
module "windows_dhcp_parser" {
  source = "git::https://github.com/microsoftexpert/terraform-google-chronicle-parser.git?ref=v1.0.0"

  instance = "00000000-0000-0000-0000-000000000000"
  location = "us"
  logtype  = "WINDOWS_DHCP"

  cbn                = base64encode("filter {... }")
  validation_skipped = true
}
```

---

## 🔌 Cross-Module Contract

**Consumes:** None — leaf module, no cross-module input dependencies.

**Emits:**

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

No `self_link` row.

---

## 📚 Example Library

<details><summary><strong>1 · CBN-authored parser (minimal)</strong></summary>

```hcl
module "windows_dhcp_parser" {
  source = "git::https://github.com/microsoftexpert/terraform-google-chronicle-parser.git?ref=v1.0.0"

  instance = "00000000-0000-0000-0000-000000000000"
  location = "us"
  logtype  = "WINDOWS_DHCP"

  cbn                = base64encode("filter {... }")
  validation_skipped = true
}
```

</details>

<details><summary><strong>2 · validated_on_empty_logs for a low-volume feed</strong></summary>

```hcl
module "rare_source_parser" {
  source = "git::https://github.com/microsoftexpert/terraform-google-chronicle-parser.git?ref=v1.0.0"

  instance = "00000000-0000-0000-0000-000000000000"
  location = "us"
  logtype  = "GENERIC_HTTP"

  cbn                     = base64encode("filter {... }")
  validated_on_empty_logs = true
}
```

> 💡 Useful for log sources that legitimately produce zero events for extended periods — avoids
> validation failures purely due to a lack of sample data.

</details>

<details><summary><strong>3 · Low-code JSON field extractor</strong></summary>

```hcl
module "linux_dhcp_parser" {
  source = "git::https://github.com/microsoftexpert/terraform-google-chronicle-parser.git?ref=v1.0.0"

  instance = "00000000-0000-0000-0000-000000000000"
  location = "us"
  logtype  = "LINUX_DHCP"

  validated_on_empty_logs = false
  validation_skipped      = true

  low_code = {
    log = base64encode("{\"event\":\"dhcp_lease\",\"ip\":\"10.0.0.5\"}")

    field_extractors = {
      log_format = "JSON"

      extractors = [
        {
          destination_path = "target.ip"
          field_path       = "ip"
        }
      ]
    }
  }
}
```

</details>

<details><summary><strong>4 · Low-code CSV extractor with a precondition</strong></summary>

```hcl
module "firewall_csv_parser" {
  source = "git::https://github.com/microsoftexpert/terraform-google-chronicle-parser.git?ref=v1.0.0"

  instance = "00000000-0000-0000-0000-000000000000"
  location = "us"
  logtype  = "FIREWALL_GENERIC"

  low_code = {
    field_extractors = {
      log_format = "CSV"

      extractors = [
        {
          destination_path   = "security_result.action"
          field_path         = "action"
          precondition_path  = "protocol"
          precondition_op    = "EQUALS"
          precondition_value = "TCP"
        }
      ]
    }
  }
}
```

</details>

<details><summary><strong>5 · Low-code XML extractor</strong></summary>

```hcl
module "xml_source_parser" {
  source = "git::https://github.com/microsoftexpert/terraform-google-chronicle-parser.git?ref=v1.0.0"

  instance = "00000000-0000-0000-0000-000000000000"
  location = "us"
  logtype  = "GENERIC_XML"

  low_code = {
    field_extractors = {
      log_format             = "XML"
      append_repeated_fields = true

      extractors = [
        {
          destination_path = "principal.hostname"
          field_path       = "//Event/Source/Hostname"
        }
      ]
    }
  }
}
```

</details>

<details><summary><strong>6 · Low-code with a GROK preprocess_config for syslog headers</strong></summary>

```hcl
module "syslog_parser" {
  source = "git::https://github.com/microsoftexpert/terraform-google-chronicle-parser.git?ref=v1.0.0"

  instance = "00000000-0000-0000-0000-000000000000"
  location = "us"
  logtype  = "GENERIC_SYSLOG"

  low_code = {
    field_extractors = {
      log_format = "JSON"

      preprocess_config = {
        grok_regex = "%%{SYSLOGTIMESTAMP:timestamp} %%{SYSLOGHOST:hostname} %%{DATA:program}: %%{GREEDYDATA:message}"
        target     = "message"
      }
    }
  }
}
```

> ℹ️ `target` must match a SEMANTIC identifier from the GROK expression — here, `message`.

</details>

<details><summary><strong>7 · Direct value mapping (no field_path)</strong></summary>

```hcl
module "static_field_parser" {
  source = "git::https://github.com/microsoftexpert/terraform-google-chronicle-parser.git?ref=v1.0.0"

  instance = "00000000-0000-0000-0000-000000000000"
  location = "us"
  logtype  = "CUSTOM_SOURCE"

  low_code = {
    field_extractors = {
      log_format = "JSON"

      extractors = [
        {
          destination_path = "metadata.vendor_name"
          value            = "-Custom"
        }
      ]
    }
  }
}
```

> 💡 `value` maps a fixed literal directly to `destination_path`, without reading from the raw
> log at all.

</details>

<details><summary><strong>8 · Disabling auto-upgrade via version_info</strong></summary>

```hcl
module "pinned_parser" {
  source = "git::https://github.com/microsoftexpert/terraform-google-chronicle-parser.git?ref=v1.0.0"

  instance = "00000000-0000-0000-0000-000000000000"
  location = "us"
  logtype  = "LINUX_DHCP"

  cbn = base64encode("filter {... }")

  version_info = {
    auto_upgrade_disabled = true
  }
}
```

</details>

<details><summary><strong>9 · Relying on the default deletion_policy = "PREVENT"</strong></summary>

```hcl
module "windows_dhcp_parser" {
  source = "git::https://github.com/microsoftexpert/terraform-google-chronicle-parser.git?ref=v1.0.0"

  instance = "00000000-0000-0000-0000-000000000000"
  location = "us"
  logtype  = "WINDOWS_DHCP"

  cbn                = base64encode("filter {... }")
  validation_skipped = true
}
```

> ℹ️ No `deletion_policy` set — the module default of `"PREVENT"` applies.

</details>

<details><summary><strong>10 · deletion_policy = "DELETE" opt-out</strong></summary>

```hcl
module "scratch_parser" {
  source = "git::https://github.com/microsoftexpert/terraform-google-chronicle-parser.git?ref=v1.0.0"

  instance        = "00000000-0000-0000-0000-000000000000"
  location        = "us"
  logtype         = "SCRATCH_TEST"
  deletion_policy = "DELETE"

  cbn                = base64encode("filter {... }")
  validation_skipped = true
}
```

</details>

<details><summary><strong>11 · Custom timeouts</strong></summary>

```hcl
module "windows_dhcp_parser" {
  source = "git::https://github.com/microsoftexpert/terraform-google-chronicle-parser.git?ref=v1.0.0"

  instance = "00000000-0000-0000-0000-000000000000"
  location = "us"
  logtype  = "WINDOWS_DHCP"

  cbn                = base64encode("filter {... }")
  validation_skipped = true

  timeouts = {
    create = "10m"
    update = "10m"
  }
}
```

</details>

<details><summary><strong>12 · 🏗️ Multiple low-code extractors composed for one log source</strong></summary>

```hcl
module "combined_field_parser" {
  source = "git::https://github.com/microsoftexpert/terraform-google-chronicle-parser.git?ref=v1.0.0"

  instance = "00000000-0000-0000-0000-000000000000"
  location = "us"
  logtype  = "CUSTOM_APP_LOG"

  validated_on_empty_logs = false
  validation_skipped      = false

  low_code = {
    log = base64encode("{\"user\":\"jdoe\",\"action\":\"login\",\"result\":\"success\"}")

    field_extractors = {
      log_format = "JSON"

      extractors = [
        {
          destination_path = "principal.user.userid"
          field_path       = "user"
        },
        {
          destination_path = "metadata.product_event_type"
          field_path       = "action"
        },
        {
          destination_path   = "security_result.action"
          field_path         = "result"
          precondition_path  = "result"
          precondition_op    = "EQUALS"
          precondition_value = "success"
          value              = "ALLOW"
        }
      ]
    }
  }

  version_info = {
    auto_upgrade_disabled = false
  }
}
```

> 🔗 Combines multiple `extractors` entries, a precondition, and `version_info` in one composition
> — the most complete low-code example in this library.

</details>

---

## 📥 Inputs

| Variable | Type | Default | Notes |
|---|---|---|---|
| `instance` | `string` | — (required) | Caller-supplied literal |
| `location` | `string` | — (required) | e.g. `"us"` |
| `logtype` | `string` | — (required) | Force-new |
| `cbn` | `string` | `null` | Base64-encoded CBN config text |
| `low_code` | `object({...})` | `null` | Alternative to `cbn` — structured field extractors |
| `validated_on_empty_logs` | `bool` | `null` | |
| `validation_skipped` | `bool` | `null` | |
| `version_info` | `object({ auto_upgrade_disabled = bool })` | `null` | `auto_upgrade_disabled` required if set |
| `deletion_policy` | `string` | `"PREVENT"` | Closed enum; house extension over provider default |
| `timeouts` | `object({...})` | `null` | create/update/delete |

No `labels` variable.

<details><summary><strong>Full <code>low_code</code> object shape</strong></summary>

```hcl
object({
 log = optional(string) # base64-encoded sample log
 field_extractors = optional(object({
 append_repeated_fields = optional(bool)
 log_format = optional(string) # JSON | CSV | XML
 extractors = optional(list(object({
 destination_path = optional(string)
 field_path = optional(string)
 precondition_op = optional(string) # EQUALS | NOT_EQUALS
 precondition_path = optional(string)
 precondition_value = optional(string)
 value = optional(string)
 })))
 preprocess_config = optional(object({
 grok_regex = optional(string)
 target = optional(string)
 }))
 }))
})
```

</details>

---

## 🧾 Outputs

| Output | Description |
|---|---|
| `id` | Terraform-internal id |
| `name` | Full resource name |
| `parser` | Server-generated parser ID |
| `type` | Computed: CUSTOM or PREBUILT |
| `state` | Computed: ACTIVE or INACTIVE |
| `release_stage` | Computed release lifecycle stage |
| `validation_stage` | Computed validation lifecycle stage |
| `validation_report` | Computed validation report text |
| `creator` | Computed creator metadata |
| `changelogs` | Computed changelog entries |

No `self_link`, no labels-related outputs.

---

## 🧠 Architecture Notes

- **`cbn`/`low_code.log` require base64 encoding** — confirmed via live doc examples; this
 module does not encode on the caller's behalf, matching the provider's own literal argument
 contract.
- **`cbn` and `low_code` are independently optional** — the docs never state they are mutually
 exclusive, so this module does not enforce a choice via `validation{}` (reserved for confirmed
 closed value sets, not unconfirmed API-level constraints).
- **`version_info.auto_upgrade_disabled` is required within its object** if the object is set at
 all — every other `version_info` field is computed.
- **No `labels`, no `self_link`** — family-wide facts.

---

## 🧱 Design Principles

| Concern | Secure default | Opt-out (explicit) |
|---|---|---|
| Accidental destroy of a live custom parser | `deletion_policy = "PREVENT"` (house extension over the provider's native `"DELETE"` default) | Caller sets `"DELETE"` or `"ABANDON"` explicitly |

---

## 🚀 Runbook

```powershell
cd terraform-google-chronicle-parser
terraform init -backend=false
terraform validate
terraform fmt -check
```

---

## 🧪 Testing

`validate`/`fmt` confirm `low_code.field_extractors.log_format`'s closed enum,
`extractors[*].precondition_op`'s closed enum, and internal type consistency, but cannot confirm
that base64-decoded `cbn`/`low_code.log` content is syntactically valid CBN/log data, or that the
parser actually passes Chronicle's own validation — those are API-level outcomes only `apply` can
surface, reflected afterward in `validation_stage`/`validation_report`.

---

## 💬 Example Output

```
$ terraform output
id = "projects/casey-prod/locations/us/instances/00000000-0000-0000-0000-000000000000/logTypes/WINDOWS_DHCP/parsers/pa_a1b2c3d4"
name = "projects/casey-prod/locations/us/instances/00000000-0000-0000-0000-000000000000/logTypes/WINDOWS_DHCP/parsers/pa_a1b2c3d4"
parser = "pa_a1b2c3d4"
type = "CUSTOM"
state = "ACTIVE"
release_stage = "RELEASE"
validation_stage = "PASSED"
```

---

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `validation_stage` shows FAILED | Malformed `cbn`/`low_code` content, or sample logs don't match the extractor configuration | Inspect `validation_report` for details |
| Apply fails: cbn appears malformed | Content passed to `cbn` was not base64-encoded | Wrap the raw config text in `base64encode(...)` |
| Parser rejected due to no matching logs | No logs of this `logtype` reached Chronicle yet | Set `validated_on_empty_logs = true` if this is expected for a low-volume source |
| Parser unexpectedly auto-upgraded | `version_info.auto_upgrade_disabled` was left `false`/unset | Set `version_info = { auto_upgrade_disabled = true }` to pin the current version |

---

## 🔗 Related Docs

- [`google_chronicle_parser` provider docs](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/chronicle_parser)
- This module's `SCOPE.md`
