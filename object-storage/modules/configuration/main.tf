# Copyright (c) 2026 Oracle and/or its affiliates.
# Licensed under the Universal Permissive License v 1.0 as shown at https://oss.oracle.com/licenses/upl.

variable "object_storage_configuration" {
  description = "Buckets keyed by logical name, with optional compartment, Vault key, and tag defaults."
  type = object({
    default_compartment_id = optional(string)
    default_kms_key_id     = optional(string)
    default_defined_tags   = optional(map(string))
    default_freeform_tags  = optional(map(string))
    buckets = optional(map(object({
      name                  = string
      is_public             = optional(bool, false)
      compartment_id        = optional(string)
      kms_key_id            = optional(string)
      defined_tags          = optional(map(string))
      freeform_tags         = optional(map(string))
      storage_tier          = optional(string)
      auto_tiering          = optional(string)
      versioning            = optional(string)
      object_events_enabled = optional(bool)
      lifecycle_rules = optional(map(object({
        action             = string
        age_in_days        = number
        target             = optional(string)
        inclusion_prefixes = optional(set(string), [])
        is_enabled         = optional(bool, true)
      })), {})
    })), {})
  })

  validation {
    condition = var.object_storage_configuration == null ? true : alltrue([
      for bucket in values(var.object_storage_configuration.buckets) : try(trimspace(bucket.name) != "", false)
    ])
    error_message = "Every bucket must have a non-empty name."
  }

  validation {
    condition = var.object_storage_configuration == null ? true : alltrue([
      for bucket in values(var.object_storage_configuration.buckets) : try(alltrue([
        for rule in values(bucket.lifecycle_rules) : rule != null
      ]), false)
    ])
    error_message = "Each lifecycle_rules entry must be a non-null rule object."
  }
}

output "value" {
  value = var.object_storage_configuration
}
