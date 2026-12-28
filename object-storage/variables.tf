# Copyright (c) 2026 Oracle and/or its affiliates.
# Licensed under the Universal Permissive License v 1.0 as shown at https://oss.oracle.com/licenses/upl.

variable "tenancy_ocid" {
  description = "OCID of the tenancy that owns the Object Storage namespace."
  type        = string
  nullable    = false
}

variable "object_storage_configuration" {
  description = "Buckets keyed by logical name, with optional compartment, Vault key and tag defaults. See the [configuration schema](./modules/configuration/main.tf)."
  # Keep the original rule keys for comparison with the typed configuration.
  type    = any
  default = null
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
