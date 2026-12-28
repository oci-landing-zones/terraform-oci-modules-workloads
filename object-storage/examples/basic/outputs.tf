# Copyright (c) 2026 Oracle and/or its affiliates.
# Licensed under the Universal Permissive License v 1.0 as shown at https://oss.oracle.com/licenses/upl.

output "buckets" {
  description = "Provisioned Object Storage buckets keyed by configuration key."
  value       = module.object_storage.buckets
}
