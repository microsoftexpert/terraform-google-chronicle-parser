# main.tf — terraform-google-chronicle-parser
#
# Standalone module: `google_chronicle_parser.this`. Renders whichever of `cbn`/`low_code` the
# caller supplied — confirmed independent, alternative authoring styles via the resource's own
# live doc examples (each example uses only one).

resource "google_chronicle_parser" "this" {
 instance = var.instance
 location = var.location
 logtype = var.logtype
 cbn = var.cbn
 validated_on_empty_logs = var.validated_on_empty_logs
 validation_skipped = var.validation_skipped
 deletion_policy = var.deletion_policy

 dynamic "low_code" {
 for_each = var.low_code != null ? [var.low_code]: []
 content {
 log = try(low_code.value.log, null)

 dynamic "field_extractors" {
 for_each = try(low_code.value.field_extractors, null) != null ? [low_code.value.field_extractors]: []
 content {
 append_repeated_fields = try(field_extractors.value.append_repeated_fields, null)
 log_format = try(field_extractors.value.log_format, null)

 dynamic "extractors" {
 for_each = try(field_extractors.value.extractors, [])
 content {
 destination_path = try(extractors.value.destination_path, null)
 field_path = try(extractors.value.field_path, null)
 precondition_op = try(extractors.value.precondition_op, null)
 precondition_path = try(extractors.value.precondition_path, null)
 precondition_value = try(extractors.value.precondition_value, null)
 value = try(extractors.value.value, null)
 }
 }

 dynamic "preprocess_config" {
 for_each = try(field_extractors.value.preprocess_config, null) != null ? [field_extractors.value.preprocess_config]: []
 content {
 grok_regex = try(preprocess_config.value.grok_regex, null)
 target = try(preprocess_config.value.target, null)
 }
 }
 }
 }
 }
 }

 dynamic "version_info" {
 for_each = var.version_info != null ? [var.version_info]: []
 content {
 auto_upgrade_disabled = version_info.value.auto_upgrade_disabled
 }
 }

 dynamic "timeouts" {
 for_each = var.timeouts != null ? [var.timeouts]: []
 content {
 create = try(timeouts.value.create, null)
 update = try(timeouts.value.update, null)
 delete = try(timeouts.value.delete, null)
 }
 }
}
