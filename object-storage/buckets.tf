# Copyright (c) 2026 Oracle and/or its affiliates.
# Licensed under the Universal Permissive License v 1.0 as shown at https://oss.oracle.com/licenses/upl.

module "configuration" {
  source = "./modules/configuration"

  object_storage_configuration = var.object_storage_configuration
}

locals {
  configuration = module.configuration.value
  buckets       = local.configuration == null ? {} : local.configuration.buckets

  compartment_refs = {
    for key, bucket in local.buckets : key => bucket.compartment_id != null ? bucket.compartment_id : local.configuration.default_compartment_id
  }
  kms_key_refs = {
    for key, bucket in local.buckets : key => bucket.kms_key_id != null ? bucket.kms_key_id : local.configuration.default_kms_key_id
  }
  compartment_ids = {
    for key, ref in local.compartment_refs : key => ref == null ? null : (startswith(ref, "ocid1.") ? ref : try(var.compartments_dependency[ref].id, null))
  }
  kms_key_ids = {
    for key, ref in local.kms_key_refs : key => ref == null ? null : (startswith(ref, "ocid1.") ? ref : try(var.kms_dependency[ref].id, null))
  }
}

data "oci_objectstorage_namespace" "this" {
  count          = length(local.buckets) > 0 ? 1 : 0
  compartment_id = var.tenancy_ocid
}

resource "oci_objectstorage_bucket" "these" {
  for_each = local.buckets

  name                  = each.value.name
  access_type           = each.value.is_public ? "ObjectReadWithoutList" : "NoPublicAccess"
  namespace             = data.oci_objectstorage_namespace.this[0].namespace
  compartment_id        = local.compartment_ids[each.key]
  kms_key_id            = local.kms_key_ids[each.key]
  storage_tier          = each.value.storage_tier
  auto_tiering          = each.value.auto_tiering
  versioning            = each.value.versioning
  object_events_enabled = each.value.object_events_enabled
  defined_tags          = each.value.defined_tags != null ? each.value.defined_tags : local.configuration.default_defined_tags
  freeform_tags         = each.value.freeform_tags != null ? each.value.freeform_tags : local.configuration.default_freeform_tags

  lifecycle {
    precondition {
      condition     = local.compartment_ids[each.key] != null
      error_message = "Bucket ${each.key} requires compartment_id or default_compartment_id set to an OCID or a key in compartments_dependency."
    }
    precondition {
      condition     = local.kms_key_refs[each.key] == null || local.kms_key_ids[each.key] != null
      error_message = "The Vault key for bucket ${each.key} must be an OCID or a key in kms_dependency."
    }
    precondition {
      condition     = each.value.storage_tier == null ? true : contains(["Standard", "Archive"], each.value.storage_tier)
      error_message = "The storage_tier for bucket ${each.key} must be Standard or Archive."
    }
    precondition {
      condition     = each.value.auto_tiering == null ? true : contains(["Disabled", "InfrequentAccess"], each.value.auto_tiering)
      error_message = "The auto_tiering setting for bucket ${each.key} must be Disabled or InfrequentAccess."
    }
    precondition {
      condition     = each.value.storage_tier != "Archive" || each.value.auto_tiering != "InfrequentAccess"
      error_message = "Auto-tiering requires a Standard bucket. Bucket ${each.key} uses the Archive storage tier."
    }
    precondition {
      condition     = each.value.versioning == null ? true : contains(["Disabled", "Enabled", "Suspended"], each.value.versioning)
      error_message = "The versioning setting for bucket ${each.key} must be Disabled, Enabled, or Suspended."
    }
  }
}
