# Copyright (c) 2026 Oracle and/or its affiliates.
# Licensed under the Universal Permissive License v 1.0 as shown at https://oss.oracle.com/licenses/upl.

output "buckets" {
  description = "Buckets keyed by configuration key, with their OCID, name, namespace, and compartment OCID."
  value = {
    for key, bucket in oci_objectstorage_bucket.these : key => {
      id             = bucket.bucket_id
      name           = bucket.name
      namespace      = bucket.namespace
      compartment_id = bucket.compartment_id
    }
  }
}
