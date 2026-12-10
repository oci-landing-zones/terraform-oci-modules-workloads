# Copyright (c) 2026 Oracle and/or its affiliates.
# Licensed under the Universal Permissive License v 1.0 as shown at https://oss.oracle.com/licenses/upl.

terraform {
  required_version = ">= 1.3.0"
  required_providers {
    oci = {
      source  = "oracle/oci"
      version = ">= 6.29.0"
    }
  }
}

variable "tenancy_ocid" {
  description = "OCID of the tenancy that owns the bucket."
  type        = string
}

variable "compartment_ocid" {
  description = "OCID of the compartment authorized to use lifecycle policies."
  type        = string
}

variable "bucket_name" {
  description = "Name for the new bucket, unique in the deployment region and namespace."
  type        = string
}

module "object_storage" {
  source = "../.."

  tenancy_ocid = var.tenancy_ocid
  object_storage_configuration = {
    default_compartment_id = var.compartment_ocid
    default_freeform_tags  = { workload = "application" }
    buckets = {
      application = {
        name       = var.bucket_name
        versioning = "Enabled"
        lifecycle_rules = {
          clean-incomplete-uploads = {
            action      = "ABORT"
            age_in_days = 7
          }
        }
      }
    }
  }
}

output "buckets" {
  description = "Provisioned Object Storage buckets keyed by configuration key."
  value       = module.object_storage.buckets
}
