# Copyright (c) 2026 Oracle and/or its affiliates.
# Licensed under the Universal Permissive License v 1.0 as shown at https://oss.oracle.com/licenses/upl.

locals {
  lifecycle_rules = {
    for bucket_key, bucket in local.buckets : bucket_key => {
      for rule_name, rule in bucket.lifecycle_rules : rule_name => merge(rule, {
        target = rule.target != null ? rule.target : (rule.action == "ABORT" ? "multipart-uploads" : "objects")
      })
    } if length(bucket.lifecycle_rules) > 0
  }

  # Terraform drops extra object attributes during type conversion. An ignored
  # prefix or enable flag could turn a scoped or paused rule into a bucket-wide delete.
  unsupported_rule_fields = {
    for bucket_key, rules in local.lifecycle_rules : bucket_key => flatten([
      for name, rule in rules : [
        for field in setsubtract(keys(var.object_storage_configuration.buckets[bucket_key].lifecycle_rules[name]), keys(rule)) :
        "${name}.${field}"
      ]
    ])
  }

  lifecycle_bucket_settings = {
    for key in keys(local.lifecycle_rules) : key => {
      auto_tiering = coalesce(local.buckets[key].auto_tiering, oci_objectstorage_bucket.these[key].auto_tiering, "Disabled")
      versioning   = coalesce(local.buckets[key].versioning, oci_objectstorage_bucket.these[key].versioning, "Disabled")
    }
  }
}

resource "oci_objectstorage_object_lifecycle_policy" "these" {
  for_each = local.lifecycle_rules

  bucket    = oci_objectstorage_bucket.these[each.key].name
  namespace = oci_objectstorage_bucket.these[each.key].namespace

  dynamic "rules" {
    for_each = each.value
    content {
      name        = rules.key
      action      = rules.value.action
      is_enabled  = rules.value.is_enabled
      target      = rules.value.target
      time_amount = tostring(rules.value.age_in_days)
      time_unit   = "DAYS"

      dynamic "object_name_filter" {
        for_each = length(rules.value.inclusion_prefixes) > 0 ? [rules.value.inclusion_prefixes] : []
        content {
          inclusion_prefixes = object_name_filter.value
        }
      }
    }
  }

  lifecycle {
    precondition {
      condition     = length(local.unsupported_rule_fields[each.key]) == 0
      error_message = "Bucket ${each.key} has unsupported lifecycle_rules attributes: ${join(", ", local.unsupported_rule_fields[each.key])}."
    }
    precondition {
      condition = alltrue([
        for rule in values(each.value) : try(rule.age_in_days > 0 && floor(rule.age_in_days) == rule.age_in_days, false)
      ])
      error_message = "Every lifecycle rule for bucket ${each.key} requires age_in_days to be a positive whole number."
    }
    precondition {
      condition = alltrue([
        for rule in values(each.value) : alltrue([for prefix in rule.inclusion_prefixes : prefix != null && prefix != ""])
      ])
      error_message = "Lifecycle rule inclusion_prefixes for bucket ${each.key} must be non-empty strings."
    }
    precondition {
      condition = alltrue([
        for rule in values(each.value) : rule.action == "ABORT"
        ? rule.target == "multipart-uploads" && length(rule.inclusion_prefixes) == 0
        : try(contains(["ARCHIVE", "INFREQUENT_ACCESS", "DELETE"], rule.action), false) && contains(["objects", "previous-object-versions"], rule.target)
      ])
      error_message = "Lifecycle rules for bucket ${each.key} must use ABORT for unfiltered multipart uploads, or ARCHIVE, INFREQUENT_ACCESS, or DELETE for objects or previous object versions."
    }
    precondition {
      condition = alltrue([
        for rule in values(each.value) : rule.action != "INFREQUENT_ACCESS" || local.lifecycle_bucket_settings[each.key].auto_tiering != "InfrequentAccess"
      ])
      error_message = "Bucket ${each.key} cannot use an INFREQUENT_ACCESS lifecycle rule with auto-tiering enabled."
    }
    precondition {
      condition = alltrue([
        for rule in values(each.value) : rule.target != "previous-object-versions" || contains(["Enabled", "Suspended"], local.lifecycle_bucket_settings[each.key].versioning)
      ])
      error_message = "Lifecycle rules for previous object versions on bucket ${each.key} require versioning to be Enabled or Suspended."
    }
  }
}
