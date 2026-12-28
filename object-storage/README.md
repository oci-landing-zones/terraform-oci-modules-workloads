# OCI Landing Zones Object Storage Module

![Landing Zone logo](../landing_zone_300.png)

This module manages Object Storage buckets and lifecycle policies in Oracle Cloud Infrastructure (OCI). You can define multiple buckets in the same configuration and use compartments and encryption keys managed by other OCI Landing Zones modules.

Check [module specification](./SPEC.md) for a full description of module requirements, supported variables, managed resources and outputs.

Check the [examples](./examples/) folder for actual module usage.

- [Features](#features)
- [Requirements](#requirements)
- [How to Invoke the Module](#invoke)
- [Module Functioning](#functioning)
  - [Object Storage](#storage)
    - [Buckets](#buckets)
    - [Lifecycle Rules](#lifecycle-rules)
    - [Managing an Existing Lifecycle Policy](#import)
  - [External Dependencies](#ext-dep)
- [Related Documentation](#related)
- [Known Issues](#issues)

## <a name="features">Features</a>

### <a name="bucket-features">Object Storage Buckets</a>
- Standard and Archive buckets, private by default, with optional public read access.
- Data at rest encryption with Oracle-managed keys or customer-managed keys from OCI Vault.
- Automatic tiering of objects in Standard buckets.
- Object versioning and object events.

### <a name="lifecycle-features">Lifecycle Policies</a>
- Archiving, moving to Infrequent Access or deleting objects and previous object versions.
- Filtering objects by name prefix.
- Aborting incomplete multipart uploads.

## <a name="requirements">Requirements</a>
### Terraform Version >= 1.3.0

This module requires Terraform version 1.3.0 or greater for optional object type attributes and OCI Terraform Provider version 6.29.0 or greater.

### IAM Permissions

The following OCI IAM policy statements grant the group running Terraform access to the tenancy namespace and the compartment where the buckets are defined.

```text
Allow group <GROUP-NAME> to read objectstorage-namespaces in tenancy
Allow group <GROUP-NAME> to manage buckets in compartment id <BUCKET-COMPARTMENT-OCID>
```

For managing lifecycle policies, grant the group the additional object permissions below. In the root compartment, authorize the regional Object Storage service to perform the actions defined in the rules. The following statements cover aborting multipart uploads and deleting current objects in Frankfurt. Replace *eu-frankfurt-1* with the region of your buckets in all service statements.

```text
Allow group <GROUP-NAME> to manage objects in compartment id <BUCKET-COMPARTMENT-OCID> where any {request.permission='OBJECT_CREATE', request.permission='OBJECT_DELETE'}
Allow service objectstorage-eu-frankfurt-1 to manage object-family in compartment id <BUCKET-COMPARTMENT-OCID> where any {request.permission='BUCKET_INSPECT', request.permission='BUCKET_READ', request.permission='OBJECT_INSPECT', request.permission='OBJECT_DELETE'}
```

For rules that change the storage tier, include *OBJECT_UPDATE_TIER* in both statements. For rules that delete previous object versions, include *OBJECT_VERSION_DELETE*. For automatic tiering, see [Auto-Tiering permissions](https://docs.oracle.com/en-us/iaas/Content/Object/Concepts/understandingstoragetiers.htm#auto-tiering).

For encrypting buckets with a customer-managed key, allow the group to associate the key with a bucket and the regional Object Storage service to use the key. The following statements apply to a specific key in the compartment where the key is defined.

```text
Allow group <GROUP-NAME> to use key-delegate in compartment id <KEY-COMPARTMENT-OCID> where target.key.id = '<KEY-OCID>'
Allow service objectstorage-eu-frankfurt-1 to use keys in compartment id <KEY-COMPARTMENT-OCID> where target.key.id = '<KEY-OCID>'
```

## <a name="invoke">How to Invoke the Module</a>

Terraform modules can be invoked locally or remotely.

For invoking the module locally, set the module *source* attribute to the module file path. The following example assumes the module is two folders up in the file system, as in the [basic example](./examples/basic/).

```hcl
module "object_storage" {
  source = "../.."
  providers = {
    oci = oci
  }
  tenancy_ocid                 = var.tenancy_ocid
  object_storage_configuration = var.object_storage_configuration
}
```

For invoking the module remotely, set the module *source* attribute to the *object-storage* folder in this repository.

```hcl
module "object_storage" {
  source = "git::https://github.com/oci-landing-zones/terraform-oci-modules-workloads.git//object-storage"
  providers = {
    oci = oci
  }
  tenancy_ocid                 = var.tenancy_ocid
  object_storage_configuration = var.object_storage_configuration
}
```

For referring to a specific module version, append *?ref=\<RELEASE-TAG\>* to the *source* attribute value. Select a [Workloads release](https://github.com/oci-landing-zones/terraform-oci-modules-workloads/releases) that includes the Object Storage module.

```hcl
source = "git::https://github.com/oci-landing-zones/terraform-oci-modules-workloads.git//object-storage?ref=<RELEASE-TAG>"
```

## <a name="functioning">Module Functioning</a>

The module uses two primary variables to manage Object Storage. You can also supply the optional maps described in [External Dependencies](#ext-dep).

- **tenancy_ocid** &ndash; The OCID of the tenancy that owns the Object Storage namespace. The module uses the region configured for the OCI provider.
- **object_storage_configuration** &ndash; (Optional) The [configuration](./modules/configuration/main.tf) for buckets and their lifecycle policies. The OCI Landing Zones Orchestrator uses the same configuration.

### <a name="storage">Object Storage</a>

The **object_storage_configuration** variable contains a set of attributes with the prefix **default_** and an attribute named **buckets**. Each bucket inherits the corresponding default if its attribute is omitted or set to `null`.

- **default_compartment_id** &ndash; (Optional) The default compartment for all buckets. Use a literal OCID or an identifying key in *compartments_dependency*. The *compartment_id* attribute overrides this value for an individual bucket. See [External Dependencies](#ext-dep).
- **default_kms_key_id** &ndash; (Optional) The default encryption key for all buckets. Use a literal OCID or an identifying key in *kms_dependency*. The *kms_key_id* attribute overrides this value for an individual bucket. See [External Dependencies](#ext-dep).
- **default_defined_tags** &ndash; (Optional) The default defined tags for all buckets. Create the tag namespaces and tag definitions before deploying the buckets.
- **default_freeform_tags** &ndash; (Optional) The default freeform tags for all buckets.

#### <a name="buckets">Buckets</a>

Buckets are defined using the optional **buckets** attribute. In Terraform terms, it is a map of objects, each with an identifying key. If *buckets* is omitted, null or empty, the module skips the namespace lookup and creates no buckets.

Each bucket supports the following attributes.

- **name** &ndash; The bucket name in OCI. It must be unique within the namespace and region.
- **is_public** &ndash; (Optional) Whether to allow public reads. The default is false ("NoPublicAccess"), including when omitted or null. Set *is_public* to true ("ObjectReadWithoutList") to let anyone with an object's URL read it. This applies to **all existing and future objects**. It does not allow anonymous listing or writes. [Security zones](https://docs.oracle.com/en-us/iaas/Content/Object/Tasks/managingbuckets_topic-To_change_the_visibility_of_a_bucket.htm) can prevent public access.
- **compartment_id** &ndash; (Optional) The bucket compartment OCID or an identifying key in *compartments_dependency*. Required if *default_compartment_id* is undefined.
- **kms_key_id** &ndash; (Optional) The encryption key OCID or an identifying key in *kms_dependency*. If neither *kms_key_id* nor *default_kms_key_id* is defined, OCI encrypts new buckets with an Oracle-managed key.
- **defined_tags** &ndash; (Optional) The defined tags for the bucket. This map replaces *default_defined_tags*. Use `{}` to omit the default defined tags.
- **freeform_tags** &ndash; (Optional) The freeform tags for the bucket. This map replaces *default_freeform_tags*. Use `{}` to omit the default freeform tags.
- **storage_tier** &ndash; (Optional) The bucket storage tier. Valid values are "Standard" (OCI default) and "Archive". **Changing the storage tier requires bucket replacement.**
- **auto_tiering** &ndash; (Optional) Whether OCI automatically moves objects between the Standard and Infrequent Access tiers. Valid values are "Disabled" and "InfrequentAccess". Automatic tiering requires a Standard bucket. See [Known Issues](#issues).
- **versioning** &ndash; (Optional) The object versioning status. For a new bucket, valid values are "Disabled" (OCI default) and "Enabled". Once enabled, versioning can be suspended with "Suspended" and resumed with "Enabled".
- **object_events_enabled** &ndash; (Optional) Whether Object Storage emits events for object operations.
- **lifecycle_rules** &ndash; (Optional) A map of [lifecycle rules](#lifecycle-rules) for the bucket.

The **buckets** output contains the *id* (bucket OCID), *name*, *namespace* and *compartment_id* of each bucket. Keep the identifying keys stable across deployments. For example, `module.object_storage.buckets["APP-BUCKET"].id` returns the OCID of the bucket identified by *APP-BUCKET* in the [basic example](./examples/basic/input.auto.tfvars.template).

#### <a name="lifecycle-rules">Lifecycle Rules</a>

Lifecycle rules are defined using the optional **lifecycle_rules** attribute. It is a map of objects where each identifying key is the rule name in OCI. The module manages one lifecycle policy for each bucket with one or more rules.

- **action** &ndash; The action to perform. Valid values are "ARCHIVE", "INFREQUENT_ACCESS", "DELETE" and "ABORT".
- **age_in_days** &ndash; The number of days before the rule applies. Specify a positive whole number.
- **target** &ndash; (Optional) The resources to which the action applies. The default is "objects" for "ARCHIVE", "INFREQUENT_ACCESS" and "DELETE". These actions also support "previous-object-versions" when *versioning* is "Enabled" or "Suspended". "ABORT" applies only to "multipart-uploads", its default target.
- **inclusion_prefixes** &ndash; (Optional) A set of nonempty object name prefixes, such as `["logs/"]`. Omit this attribute for "ABORT".
- **is_enabled** &ndash; (Optional) Whether the rule is enabled. Default is true. Set to false to suspend the rule.

**Note** &ndash; Without *inclusion_prefixes*, an enabled "DELETE" rule applies to every object in its target that meets the age requirement, including existing objects. The module rejects unknown rule attributes. When calling the module from another module, pass through the original configuration using `type = any` so that Terraform preserves all rule attributes for validation.

In the [basic example](./examples/basic/input.auto.tfvars.template), the *clean-incomplete-uploads* rule aborts multipart uploads after seven days. The following configuration adds an Archive bucket. Both buckets use the compartment *APP-CMP* and encryption key *APP-KEY* defined in [External Dependencies](#ext-dep). *ARCHIVE-BUCKET* overrides the default freeform tags.

```hcl
object_storage_configuration = {
  default_compartment_id = "APP-CMP"
  default_kms_key_id     = "APP-KEY"
  default_freeform_tags  = { workload = "application" }
  buckets = {
    APP-BUCKET = {
      name       = "application-data"
      versioning = "Enabled"
      lifecycle_rules = {
        clean-incomplete-uploads = {
          action      = "ABORT"
          age_in_days = 7
        }
      }
    }
    ARCHIVE-BUCKET = {
      name          = "application-archive"
      storage_tier  = "Archive"
      freeform_tags = { workload = "archive" }
    }
  }
}
```

#### <a name="import">Managing an Existing Lifecycle Policy</a>

OCI replaces the entire lifecycle policy when it saves a bucket's rules. If the bucket already has a policy, define **all existing rules** in *lifecycle_rules* and **import the policy before running `terraform apply`**. If the module cannot express a rule, continue managing the policy separately.

For *APP-BUCKET* in the preceding configuration, replace \<NAMESPACE\> with the tenancy namespace and *application-data* with the existing bucket name. If the bucket is already in the module's Terraform state, skip the bucket import.

```shell
terraform import 'module.object_storage.oci_objectstorage_bucket.these["APP-BUCKET"]' 'n/<NAMESPACE>/b/application-data'
```

Import the lifecycle policy and confirm that the plan preserves all existing rules before applying it.

```shell
terraform import 'module.object_storage.oci_objectstorage_object_lifecycle_policy.these["APP-BUCKET"]' 'n/<NAMESPACE>/b/application-data/l'
terraform plan
```

Removing the last managed rule deletes the lifecycle policy.

### <a name="ext-dep">External Dependencies</a>

External dependencies are resources managed outside this module. To use identifying keys in place of literal OCIDs, pass the corresponding maps to the module using the following optional variables.

- **compartments_dependency** &ndash; A map of objects containing the externally managed compartments. Each object must contain an *id* attribute with the compartment OCID. The module resolves *APP-CMP* in *default_compartment_id* or *compartment_id* using a map such as the following.

```json
{
  "APP-CMP": {
    "id": "ocid1.compartment.oc1..aaaaaaaa...7xq"
  }
}
```

- **kms_dependency** &ndash; A map of objects containing the externally managed encryption keys. Each object must contain an *id* attribute with the key OCID. The module resolves *APP-KEY* in *default_kms_key_id* or *kms_key_id* using a map such as the following.

```json
{
  "APP-KEY": {
    "id": "ocid1.key.oc1.fra.ejsppeqvaafyi.abuwcl...yna"
  }
}
```

To use both maps with the preceding bucket configuration, add the following arguments to the module call.

```hcl
compartments_dependency = var.compartments_dependency
kms_dependency          = var.kms_dependency
```

## <a name="related">Related Documentation</a>

- [Object Storage Service](https://docs.oracle.com/en-us/iaas/Content/Object/home.htm)
- [Bucket Access Types in OCI Terraform Provider](https://docs.oracle.com/en-us/iaas/tools/terraform-provider-oci/latest/docs/r/objectstorage_bucket.html)
- [Object Storage IAM Permissions](https://docs.oracle.com/en-us/iaas/Content/Identity/Reference/objectstoragepolicyreference.htm)
- [Object Lifecycle Management](https://docs.oracle.com/en-us/iaas/Content/Object/Tasks/usinglifecyclepolicies.htm)
- [Using Vault Keys](https://docs.oracle.com/en-us/iaas/Content/KeyManagement/Tasks/usingkeys.htm)
- [Object Storage Bucket in OCI Terraform Provider](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/objectstorage_bucket)
- [Object Lifecycle Policy in OCI Terraform Provider](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/objectstorage_object_lifecycle_policy)

## <a name="issues">Known Issues</a>

### Buckets

1. OCI checks the current lifecycle policy when enabling automatic tiering. If a bucket has an "INFREQUENT_ACCESS" rule, remove the rule and run `terraform apply` before setting *auto_tiering* to "InfrequentAccess" in a second apply.
2. Before destroying a versioned bucket, remove all objects, previous object versions and delete markers.
