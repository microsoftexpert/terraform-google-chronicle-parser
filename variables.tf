# variables.tf — terraform-google-chronicle-parser
#
# Standalone module: `google_chronicle_parser.this`. A custom log parser can be authored two
# ways, CONFIRMED via the resource's own live doc examples: raw CBN config text (`cbn`, base64
# encoded) or a structured "low-code" field-extractor builder (`low_code`). The doc does not
# state these are mutually exclusive, and shows one example of each independently — this module
# exposes both as independent optional inputs and documents, rather than enforces, picking one.
#
# CONFIRMED: `cbn` and `low_code.log` both want BASE64-ENCODED content, per the resource's own
# live doc examples (e.g. `cbn = "ZHVtbXkgcGFyc2VyIGNvbmZpZw=="`). Callers should wrap raw config
# text in `base64encode(...)`.
#
# NO `labels` VARIABLE — family-wide fact.
# NO `self_link` ATTRIBUTE — family-wide fact.
# NO `project` VARIABLE — house rule.

variable "instance" {
 description = <<-EOT
 The Chronicle instance ID this parser belongs to (`google_chronicle_parser.this.instance`).
 Required. Caller-supplied literal.
 EOT
 type = string

 validation {
 condition = length(trimspace(var.instance)) > 0
 error_message = "instance: must be a non-empty string."
 }
}

variable "location" {
 description = <<-EOT
 The geographical region where the Chronicle instance resides, e.g. `"us"`
 (`google_chronicle_parser.this.location`). Required.
 EOT
 type = string

 validation {
 condition = length(trimspace(var.location)) > 0
 error_message = "location: must be a non-empty string."
 }
}

variable "logtype" {
 description = <<-EOT
 The log type this parser handles (`google_chronicle_parser.this.logtype`). Required.
 Force-new: part of this resource's own `name`.
 EOT
 type = string

 validation {
 condition = length(trimspace(var.logtype)) > 0
 error_message = "logtype: must be a non-empty string."
 }
}

variable "cbn" {
 description = <<-EOT
 The CBN (parser config) content, BASE64 ENCODED (`google_chronicle_parser.this.cbn`).
 Optional — one of `cbn` or `low_code` typically defines the parser's actual logic, per the
 resource's own live doc examples (each example uses only one, never both). Wrap raw config
 text in `base64encode(...)` when supplying this.
 EOT
 type = string
 default = null
}

variable "low_code" {
 description = <<-EOT
 A structured, field-extractor-based parser definition
 (`google_chronicle_parser.this.low_code`). Optional — an alternative to `cbn`.

 `log` (optional string) — the sample log used to build this parser in the UI, BASE64 ENCODED,
 per the resource's own live doc example.
 `field_extractors` (optional, single block):
 `append_repeated_fields` (optional bool) — append vs. replace repeated fields.
 `log_format` (optional, closed enum) — one of `JSON`, `CSV`, `XML`.
 `extractors` (optional list) — each entry: `destination_path`, `field_path`,
 `precondition_path`, `precondition_value` (all optional strings), `precondition_op`
 (optional, closed enum `EQUALS`/`NOT_EQUALS`), `value` (optional string, direct mapping).
 `preprocess_config` (optional, single block) — `grok_regex` (optional string, GROK syntax)
 and `target` (optional string, matching a SEMANTIC identifier from the GROK expression).
 EOT
 type = object({
 log = optional(string)
 field_extractors = optional(object({
 append_repeated_fields = optional(bool)
 log_format = optional(string)
 extractors = optional(list(object({
 destination_path = optional(string)
 field_path = optional(string)
 precondition_op = optional(string)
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
 default = null

 validation {
 condition = var.low_code == null || try(var.low_code.field_extractors.log_format, null) == null || contains(["JSON", "CSV", "XML"], var.low_code.field_extractors.log_format)
 error_message = "low_code.field_extractors.log_format: must be one of JSON, CSV, or XML."
 }

 validation {
 condition = var.low_code == null || try(var.low_code.field_extractors.extractors, null) == null || alltrue([
 for e in try(var.low_code.field_extractors.extractors, []):
 e.precondition_op == null || contains(["EQUALS", "NOT_EQUALS"], e.precondition_op)
 ])
 error_message = "low_code.field_extractors.extractors: each precondition_op, if set, must be EQUALS or NOT_EQUALS."
 }
}

variable "validated_on_empty_logs" {
 description = <<-EOT
 Whether to bypass parser validation when no logs are found
 (`google_chronicle_parser.this.validated_on_empty_logs`). Optional; defaults to `null`
 (provider default applies — validation is NOT bypassed).
 EOT
 type = bool
 default = null
}

variable "validation_skipped" {
 description = <<-EOT
 Whether to bypass parser validation entirely
 (`google_chronicle_parser.this.validation_skipped`). Optional; defaults to `null` (provider
 default applies — validation is NOT skipped).
 EOT
 type = bool
 default = null
}

variable "version_info" {
 description = <<-EOT
 Version and auto-upgrade behavior for this parser
 (`google_chronicle_parser.this.version_info`). Optional; defaults to `null`.

 `auto_upgrade_disabled` (required bool within the object, if the object is set) — whether the
 parser is excluded from Chronicle's automatic upgrade process.
 EOT
 type = object({
 auto_upgrade_disabled = bool
 })
 default = null
}

variable "deletion_policy" {
 description = <<-EOT
 Whether Terraform is prevented from destroying this parser
 (`google_chronicle_parser.this.deletion_policy`). One of `"DELETE"`, `"ABANDON"`, or
 `"PREVENT"`.

 Defaults to `"PREVENT"` — a house extension over the provider's own native `"DELETE"`
 default: an accidentally destroyed custom parser silently stops normalizing that log type's
 ingested data.
 EOT
 type = string
 default = "PREVENT"

 validation {
 condition = contains(["DELETE", "ABANDON", "PREVENT"], var.deletion_policy)
 error_message = "deletion_policy: must be one of \"DELETE\", \"ABANDON\", or \"PREVENT\"."
 }
}

variable "timeouts" {
 description = <<-EOT
 Optional create/update/delete timeouts for `google_chronicle_parser.this`.
 EOT
 type = object({
 create = optional(string)
 update = optional(string)
 delete = optional(string)
 })
 default = null
}
