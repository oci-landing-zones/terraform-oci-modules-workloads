# Copyright (c) 2026 Oracle and/or its affiliates.
# Licensed under the Universal Permissive License v 1.0 as shown at https://oss.oracle.com/licenses/upl.

module "object_storage" {
  source = "../.."
  providers = {
    oci = oci
  }
  tenancy_ocid                 = var.tenancy_ocid
  object_storage_configuration = var.object_storage_configuration
}
