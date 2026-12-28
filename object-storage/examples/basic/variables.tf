# Copyright (c) 2026 Oracle and/or its affiliates.
# Licensed under the Universal Permissive License v 1.0 as shown at https://oss.oracle.com/licenses/upl.

variable "tenancy_ocid" {
  description = "OCID of the tenancy that owns the Object Storage namespace."
  type        = string
}

variable "region" {
  description = "OCI region where the bucket is created."
  type        = string
}

variable "object_storage_configuration" {
  description = "Object Storage configuration attributes."
  type        = any
}
