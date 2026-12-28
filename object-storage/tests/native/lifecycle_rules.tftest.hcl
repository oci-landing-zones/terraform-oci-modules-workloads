# Copyright (c) 2026 Oracle and/or its affiliates.
# Licensed under the Universal Permissive License v 1.0 as shown at https://oss.oracle.com/licenses/upl.

mock_provider "oci" {}

variables {
  tenancy_ocid = "ocid1.tenancy.oc1..example"
}

run "preserve_delete_scope" {
  command = plan

  variables {
    object_storage_configuration = {
      default_compartment_id = "ocid1.compartment.oc1..example"
      buckets = {
        logs = {
          name       = "logs"
          versioning = "Enabled"
          lifecycle_rules = {
            expire = {
              action             = "DELETE"
              age_in_days        = 30
              target             = "previous-object-versions"
              inclusion_prefixes = ["logs/"]
              is_enabled         = false
            }
          }
        }
      }
    }
  }

  assert {
    condition = length(oci_objectstorage_object_lifecycle_policy.these["logs"].rules) == 1 && alltrue([
      for rule in oci_objectstorage_object_lifecycle_policy.these["logs"].rules :
      !rule.is_enabled && rule.target == "previous-object-versions" &&
      one(one(rule.object_name_filter).inclusion_prefixes) == "logs/"
    ])
    error_message = "The disabled delete rule must stay scoped to previous versions under logs/."
  }
}

run "reject_misspelled_prefix" {
  command = plan

  variables {
    object_storage_configuration = {
      default_compartment_id = "ocid1.compartment.oc1..example"
      buckets = {
        logs = {
          name = "logs"
          lifecycle_rules = {
            expire = { action = "DELETE", age_in_days = 30, inclusion_prefix = ["logs/"] }
          }
        }
      }
    }
  }

  expect_failures = [oci_objectstorage_object_lifecycle_policy.these["logs"]]
}

run "reject_misspelled_enabled" {
  command = plan

  variables {
    object_storage_configuration = {
      default_compartment_id = "ocid1.compartment.oc1..example"
      buckets = {
        logs = {
          name = "logs"
          lifecycle_rules = {
            expire = { action = "DELETE", age_in_days = 30, enabled = false }
          }
        }
      }
    }
  }

  expect_failures = [oci_objectstorage_object_lifecycle_policy.these["logs"]]
}

run "reject_misspelled_target" {
  command = plan

  variables {
    object_storage_configuration = {
      default_compartment_id = "ocid1.compartment.oc1..example"
      buckets = {
        logs = {
          name = "logs"
          lifecycle_rules = {
            expire = { action = "DELETE", age_in_days = 30, targets = "previous-object-versions" }
          }
        }
      }
    }
  }

  expect_failures = [oci_objectstorage_object_lifecycle_policy.these["logs"]]
}
