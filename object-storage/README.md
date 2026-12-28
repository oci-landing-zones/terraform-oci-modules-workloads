# OCI Landing Zones Object Storage Module

![Landing Zone logo](../landing_zone_300.png)

This module manages private Object Storage buckets and their lifecycle policies in Oracle Cloud Infrastructure (OCI). You can use the same **object_storage_configuration** variable with this module or the OCI Landing Zones Orchestrator.

See the [module specification](./SPEC.md) for requirements, input variables, resources and outputs.

See the [basic example](./examples/basic/) for a versioned bucket with a rule that aborts incomplete multipart uploads.

- [Features](#features)
- [Requirements](#requirements)
- [How to Invoke the Module](#invoke)
- [Module Functioning](#functioning)
  - [Buckets](#buckets)
  - [Lifecycle Rules](#lifecycle-rules)
  - [External Dependencies](#ext-dep)
  - [Outputs](#outputs)
- [Related Documentation](#related)

## <a name="features">Features</a>

- Private buckets in the region configured for the OCI provider.
- Encryption with Oracle-managed keys or customer-managed keys from OCI Vault.
- Standard and Archive storage tiers, automatic tiering, versioning and object events.
- Lifecycle rules for current objects, previous object versions and incomplete multipart uploads.
- Shared compartment, encryption key and tag defaults that you can override for individual buckets.

## <a name="requirements">Requirements</a>

### Terraform Version >= 1.3.0

This module requires Terraform 1.3.0 or later and OCI provider 6.29.0 or later.

### <a name="iam-permissions">IAM Permissions</a>

The group running Terraform needs permission to read the tenancy namespace and manage buckets in the target compartment. Replace the group name and compartment OCID in the following policy statements.

```text
Allow group <GROUP-NAME> to read objectstorage-namespaces in tenancy
Allow group <GROUP-NAME> to manage buckets in compartment id <BUCKET-COMPARTMENT-OCID>
```

**Lifecycle rules.** The group also needs permission to create and delete objects. Grant the regional Object Storage service permission to perform the actions in your rules. The following example covers incomplete multipart uploads and deletion of current objects in Frankfurt. Create the service policy in the root compartment and substitute the region identifier of your bucket for *eu-frankfurt-1*.

```text
Allow group <GROUP-NAME> to manage objects in compartment id <BUCKET-COMPARTMENT-OCID> where any {request.permission='OBJECT_CREATE', request.permission='OBJECT_DELETE'}
Allow service objectstorage-eu-frankfurt-1 to manage object-family in compartment id <BUCKET-COMPARTMENT-OCID> where any {request.permission='BUCKET_INSPECT', request.permission='BUCKET_READ', request.permission='OBJECT_INSPECT', request.permission='OBJECT_DELETE'}
```

For rules that change an object's storage tier, add `OBJECT_UPDATE_TIER` to both statements. For rules that delete previous versions, include `OBJECT_VERSION_DELETE`. For automatic tiering, see [Auto-Tiering permissions](https://docs.oracle.com/en-us/iaas/Content/Object/Concepts/understandingstoragetiers.htm#auto-tiering).

**Customer-managed keys.** When using OCI Vault, grant the group permission to associate the key with a bucket. Authorize the Object Storage service in the bucket region to use the key in the key compartment.

```text
Allow group <GROUP-NAME> to use key-delegate in compartment id <KEY-COMPARTMENT-OCID> where target.key.id = '<KEY-OCID>'
Allow service objectstorage-eu-frankfurt-1 to use keys in compartment id <KEY-COMPARTMENT-OCID> where target.key.id = '<KEY-OCID>'
```

## <a name="invoke">How to Invoke the Module</a>

To invoke the module locally, set *source* to the relative path of the module. The following example assumes the calling configuration is in [examples/basic](./examples/basic/).

```hcl
module "object_storage" {
  source = "../.."

  tenancy_ocid = var.tenancy_ocid
  object_storage_configuration = {
    default_compartment_id = var.compartment_ocid
    buckets = {
      application = {
        name = var.bucket_name
      }
    }
  }
}
```

To invoke the module remotely, replace *source* with the following line. Set `<RELEASE-TAG>` to a [published Workloads release](https://github.com/oci-landing-zones/terraform-oci-modules-workloads/releases) that includes the Object Storage module.

```hcl
source = "git::https://github.com/oci-landing-zones/terraform-oci-modules-workloads.git//object-storage?ref=<RELEASE-TAG>"
```

## <a name="functioning">Module Functioning</a>

The **tenancy_ocid** variable identifies the tenancy that owns the Object Storage namespace. The module looks up the namespace only when **object_storage_configuration.buckets** contains entries. If *buckets* is omitted, `null` or empty, the module creates no buckets.

See the [configuration schema](./modules/configuration/main.tf) for the object types and optional attributes. The following attributes of **object_storage_configuration** supply defaults for all buckets. A bucket inherits a default when its corresponding attribute is omitted or set to `null`.

- **default_compartment_id** &ndash; (Optional) The compartment OCID or a key in *compartments_dependency*.
- **default_kms_key_id** &ndash; (Optional) The Vault key OCID or a key in *kms_dependency*. New buckets use Oracle-managed encryption when no key is specified.
- **default_defined_tags** &ndash; (Optional) A map of defined tags. Create the tag namespaces and definitions before applying the configuration.
- **default_freeform_tags** &ndash; (Optional) A map of free-form tags.

### <a name="buckets">Buckets</a>

The **buckets** attribute is a map of objects. Each map key identifies a bucket in Terraform and in the module outputs. Keep the key stable across deployments. In the example above, *application* is the key and *var.bucket_name* supplies the bucket name in OCI.

- **name** &ndash; The bucket name. It must be unique within the namespace and region.
- **compartment_id** &ndash; (Optional) Overrides *default_compartment_id*. Supply a compartment at either level. See [External Dependencies](#ext-dep).
- **kms_key_id** &ndash; (Optional) Overrides *default_kms_key_id*.
- **defined_tags** &ndash; (Optional) Replaces *default_defined_tags*. Use `{}` to omit the default defined tags.
- **freeform_tags** &ndash; (Optional) Replaces *default_freeform_tags*. Use `{}` to omit the default free-form tags.
- **storage_tier** &ndash; (Optional) `Standard` or `Archive`. OCI creates Standard buckets by default. **Changing the storage tier requires bucket replacement.**
- **auto_tiering** &ndash; (Optional) `Disabled` or `InfrequentAccess`. Automatic tiering requires a Standard bucket.
- **versioning** &ndash; (Optional) OCI defaults to `Disabled` for a new bucket. Set `Enabled` to start or resume versioning. Use `Suspended` only on a previously versioned bucket.
- **object_events_enabled** &ndash; (Optional) Set to `true` to emit events for object operations.
- **lifecycle_rules** &ndash; (Optional) A map of [lifecycle rules](#lifecycle-rules) keyed by rule name.

### <a name="lifecycle-rules">Lifecycle Rules</a>

The module manages one lifecycle policy per bucket with a nonempty **lifecycle_rules** map. The following rule aborts multipart uploads that have remained incomplete for seven days.

```hcl
lifecycle_rules = {
  clean-incomplete-uploads = {
    action      = "ABORT"
    age_in_days = 7
  }
}
```

- **action** &ndash; `ARCHIVE`, `INFREQUENT_ACCESS`, `DELETE` or `ABORT`.
- **age_in_days** &ndash; A positive whole number of days before the rule applies.
- **target** &ndash; (Optional) Defaults to `objects` for storage tier changes and deletion. Use `previous-object-versions` for older versions on a bucket with versioning enabled or suspended. `ABORT` applies only to `multipart-uploads`, its default target.
- **inclusion_prefixes** &ndash; (Optional) A set of nonempty object name prefixes, such as `["logs/"]`. Omit this attribute for `ABORT`.
- **is_enabled** &ndash; (Optional) Defaults to `true`. Set to `false` to pause a rule.

**Review the scope of each `DELETE` rule before applying it.** Without prefixes, an enabled rule can delete every object in its target that meets the age requirement, including existing objects. The module rejects unknown rule attributes. If you call the module through a wrapper, pass the original configuration through so Terraform preserves all rule keys for validation.

To switch from an `INFREQUENT_ACCESS` rule to automatic tiering, first remove the rule and apply the change. Enable *auto_tiering* in a second apply. OCI checks the current policy when enabling automatic tiering.

#### Managing an Existing Lifecycle Policy

OCI stores all rules for a bucket in one policy. Before importing a policy, include every existing rule in *lifecycle_rules*. If the module cannot express a rule, continue managing the policy separately.

For the *application* bucket in the example, substitute the actual namespace and bucket name. If Terraform does not yet manage the bucket, import the bucket first.

```shell
terraform import 'module.object_storage.oci_objectstorage_bucket.these["application"]' 'n/<NAMESPACE>/b/<BUCKET-NAME>'
```

Once the bucket is in the module's state, import its policy and review the plan.

```shell
terraform import 'module.object_storage.oci_objectstorage_object_lifecycle_policy.these["application"]' 'n/<NAMESPACE>/b/<BUCKET-NAME>/l'
terraform plan
```

Confirm that the plan preserves every rule before applying. Removing the last managed rule deletes the lifecycle policy.

### <a name="ext-dep">External Dependencies</a>

Use the following optional variables to refer to compartments and Vault keys by their identifying keys. Each map entry must contain the resource OCID in its *id* attribute.

- **compartments_dependency** &ndash; A map of compartments referenced by *default_compartment_id* or *compartment_id*.
- **kms_dependency** &ndash; A map of Vault keys referenced by *default_kms_key_id* or *kms_key_id*.

The following module arguments use the keys *APP-CMP* and *APP-KEY* for the application bucket.

```hcl
compartments_dependency = {
  APP-CMP = { id = var.compartment_ocid }
}
kms_dependency = {
  APP-KEY = { id = var.kms_key_ocid }
}
object_storage_configuration = {
  default_compartment_id = "APP-CMP"
  default_kms_key_id     = "APP-KEY"
  buckets = {
    application = { name = var.bucket_name }
  }
}
```

### <a name="outputs">Outputs</a>

The **buckets** output uses the same keys as the input map. Each entry contains *id* (the bucket OCID), *name*, *namespace* and *compartment_id*. For example, `module.object_storage.buckets["application"].id` returns the application bucket OCID. Use the bucket name and namespace for Object Storage API requests.

## <a name="related">Related Documentation</a>

- [OCI Object Storage](https://docs.oracle.com/en-us/iaas/Content/Object/home.htm)
- [Object Storage IAM Permissions](https://docs.oracle.com/en-us/iaas/Content/Identity/Reference/objectstoragepolicyreference.htm)
- [Object Lifecycle Management](https://docs.oracle.com/en-us/iaas/Content/Object/Tasks/usinglifecyclepolicies.htm)
- [Using Vault Keys](https://docs.oracle.com/en-us/iaas/Content/KeyManagement/Tasks/usingkeys.htm)
- [Object Storage Bucket in the OCI Terraform Provider](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/objectstorage_bucket)
- [Object Lifecycle Policy in the OCI Terraform Provider](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/objectstorage_object_lifecycle_policy)
