# Copyright (c) 2026 Oracle and/or its affiliates.
# Licensed under the Universal Permissive License v 1.0 as shown at https://oss.oracle.com/licenses/upl.

variable "tenancy_ocid" {
  description = "OCID of the tenancy that owns the Object Storage namespace."
  type        = string
  nullable    = false
}

variable "object_storage_configuration" {
  description = "Buckets keyed by logical name, with optional compartment, Vault key, and tag defaults."
  type = object({
    default_compartment_id = optional(string)
    default_kms_key_id     = optional(string)
    default_defined_tags   = optional(map(string))
    default_freeform_tags  = optional(map(string))
    buckets = optional(map(object({
      name                  = string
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
  default = null

  validation {
    condition = var.object_storage_configuration == null ? true : alltrue([
      for bucket in values(var.object_storage_configuration.buckets) : try(trimspace(bucket.name) != "", false)
    ])
    error_message = "Every bucket must have a non-empty name."
  }
}

variable "compartments_dependency" {
  description = "Existing compartments keyed by the logical names used in the bucket configuration."
  type        = map(object({ id = string }))
  default     = {}
  nullable    = false
}

variable "kms_dependency" {
  description = "Existing Vault keys keyed by the logical names used in the bucket configuration."
  type        = map(object({ id = string }))
  default     = {}
  nullable    = false
}
