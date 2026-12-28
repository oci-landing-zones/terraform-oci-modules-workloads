# OCI Object Storage

This module creates private Object Storage buckets in the region of the caller's OCI provider. Use the same `object_storage_configuration` object with this module or the Landing Zones Orchestrator.

See the [module specification](./SPEC.md) for inputs and outputs and the [Terraform example](./examples/basic/) for a bucket with a lifecycle policy.

## Bucket configuration

Give each bucket a stable key in the `buckets` map and set its OCI bucket `name`. Set the compartment with `default_compartment_id` or the bucket's `compartment_id`. These fields accept OCIDs or keys in `compartments_dependency`. Use `default_kms_key_id` or the bucket's `kms_key_id` to assign a Vault key by OCID or by key in `kms_dependency`. Omit the key settings to create buckets with Oracle-managed encryption.

`default_defined_tags` and `default_freeform_tags` apply to buckets that omit the corresponding tag map or set it to null. A bucket-level map replaces the default map. Use `{}` to override a default with an empty map. Create the referenced defined tag namespaces and tag definitions before applying the bucket configuration.

Fresh buckets use the Standard tier unless `storage_tier` is set to `Archive`. Changing a bucket's default tier requires replacement. To enable automatic movement to Infrequent Access on a Standard bucket, set `auto_tiering = "InfrequentAccess"`. Set `object_events_enabled = true` to emit object events. Use `versioning = "Enabled"` to start versioning or `versioning = "Suspended"` to stop it on an existing versioned bucket. OCI uses `Disabled` for a new bucket where versioning has never been enabled.

## Lifecycle rules

Each bucket may have a `lifecycle_rules` map. Use the key as the rule name and set `action` and `age_in_days`. `ARCHIVE`, `INFREQUENT_ACCESS`, and `DELETE` apply to `objects` by default. To act on older object versions, set `target = "previous-object-versions"` on a bucket with versioning enabled or suspended. Use `inclusion_prefixes` to restrict an object rule to matching names. `ABORT` cleans up incomplete multipart uploads and defaults to `multipart-uploads`. Set `is_enabled = false` to pause a rule. When auto-tiering is enabled, use auto-tiering to move objects to Infrequent Access.

Review the target, prefixes and enabled state before applying a `DELETE` rule. Without prefixes, an enabled rule can delete every object in its target once it reaches the specified age. The module rejects unknown rule fields. If you wrap this module, forward the original configuration so Terraform preserves all rule keys for validation.

To switch from an `INFREQUENT_ACCESS` rule to auto-tiering, remove the rule and apply before enabling auto-tiering in a second apply. OCI checks the bucket's current rules when enabling auto-tiering. [OCI storage tiers](https://docs.oracle.com/en-us/iaas/Content/Object/Concepts/understandingstoragetiers.htm#auto-tiering).

The module manages the entire lifecycle policy when `lifecycle_rules` contains entries. Adopt an existing policy only if you can express all its rules with the module's inputs. Include every rule in your configuration and import it at `module.<module_name>.oci_objectstorage_object_lifecycle_policy.these["<bucket-key>"]` with the import ID `n/<namespace>/b/<bucket-name>/l`. Confirm that the first plan leaves the rules intact before applying. Removing the last managed rule deletes the managed policy.

## Required IAM permissions

The Terraform principal needs permission to read the tenancy namespace and manage buckets in the target compartment. Configuring lifecycle rules also requires permission to create and delete objects, and to update object tiers when a rule changes their tier.

For lifecycle rules, grant the regional Object Storage service permission to inspect and read buckets, inspect objects and perform the actions in your rules. For example, to abort incomplete uploads and delete current objects in a Frankfurt compartment, attach this policy at the tenancy root and replace `<compartment_ocid>` with the bucket compartment OCID.

```text
Allow service objectstorage-eu-frankfurt-1 to manage object-family in compartment id <compartment_ocid> where any {request.permission='BUCKET_INSPECT', request.permission='BUCKET_READ', request.permission='OBJECT_INSPECT', request.permission='OBJECT_DELETE'}
```

Add `OBJECT_UPDATE_TIER` for tier changes and `OBJECT_VERSION_DELETE` for deleting previous versions. Use the service principal for the bucket region. See [Lifecycle service permissions](https://docs.oracle.com/en-us/iaas/Content/Object/Tasks/usinglifecyclepolicies.htm) and [Object Storage IAM permissions](https://docs.oracle.com/en-us/iaas/Content/Identity/Reference/objectstoragepolicyreference.htm). For automatic tiering, see [Auto-tiering permissions](https://docs.oracle.com/en-us/iaas/Content/Object/Concepts/understandingstoragetiers.htm#auto-tiering).

For customer-managed encryption, grant the Terraform principal permission to associate the key and authorize the regional Object Storage service to use it. [Vault key permissions](https://docs.oracle.com/en-us/iaas/Content/KeyManagement/Tasks/usingkeys.htm)

## Testing

With Terraform 1.7 or later, run `terraform init` and `terraform test -test-directory=tests/native` from this directory. The lifecycle tests use a mock OCI provider and require no tenancy credentials.
