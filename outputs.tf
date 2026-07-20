# No `self_link` output and no labels-related output: confirmed absent, matching every resource
# in this family.

output "id" {
 description = "Terraform-internal id of the parser."
 value = google_chronicle_parser.this.id
}

output "name" {
 description = "The resource name of the parser."
 value = google_chronicle_parser.this.name
}

output "parser" {
 description = "The server-generated ID of the parser."
 value = google_chronicle_parser.this.parser
}

output "type" {
 description = "Computed: CUSTOM or PREBUILT."
 value = google_chronicle_parser.this.type
}

output "state" {
 description = "Computed: ACTIVE or INACTIVE."
 value = google_chronicle_parser.this.state
}

output "release_stage" {
 description = "Computed release stage: RELEASE, RELEASE_CANDIDATE, ROLLBACK_CANDIDATE, ARCHIVED, FAULTY, or ARCHIVED_IN_USE."
 value = google_chronicle_parser.this.release_stage
}

output "validation_stage" {
 description = "Computed validation stage: NEW, VALIDATING, PASSED, FAILED, DELETE_CANDIDATE, INTERNAL_ERROR, or VALIDATION_SKIPPED."
 value = google_chronicle_parser.this.validation_stage
}

output "validation_report" {
 description = "Computed validation report generated during parser validation."
 value = google_chronicle_parser.this.validation_report
}

output "creator" {
 description = "Computed information about the creator of the parser."
 value = google_chronicle_parser.this.creator
}

output "changelogs" {
 description = "Computed changelogs of the parser."
 value = google_chronicle_parser.this.changelogs
}
