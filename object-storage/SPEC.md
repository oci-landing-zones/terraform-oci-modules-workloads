## Requirements

| Name | Version |
|------|---------|
| Terraform | >= 1.3.0 |
| oracle/oci | >= 6.29.0 |

## Resources

| Name | Type |
|------|------|
| [oci_objectstorage_namespace.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/data-sources/objectstorage_namespace) | data source |
| [oci_objectstorage_bucket.these](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/objectstorage_bucket) | resource |
| [oci_objectstorage_object_lifecycle_policy.these](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/objectstorage_object_lifecycle_policy) | resource |

## Inputs

| Name | Type | Default |
|------|------|---------|
| `tenancy_ocid` | `string` | Required |
| `object_storage_configuration` | See [configuration](#configuration) | `null` |
| `compartments_dependency` | `map(object({ id = string }))` | `{}` |
| `kms_dependency` | `map(object({ id = string }))` | `{}` |

### Configuration

| Attribute | Type | Default |
|-----------|------|---------|
| `default_compartment_id` | `string` | `null` |
| `default_kms_key_id` | `string` | `null` |
| `default_defined_tags` | `map(string)` | `null` |
| `default_freeform_tags` | `map(string)` | `null` |
| `buckets` | Map of [bucket objects](#bucket) | `{}` |

### Bucket

| Attribute | Type | Default |
|-----------|------|---------|
| `name` | `string` | Required |
| `compartment_id` | `string` | `default_compartment_id` |
| `kms_key_id` | `string` | `default_kms_key_id` |
| `defined_tags` | `map(string)` | `default_defined_tags` |
| `freeform_tags` | `map(string)` | `default_freeform_tags` |
| `storage_tier` | `Standard` or `Archive` | OCI default |
| `auto_tiering` | `Disabled` or `InfrequentAccess` | OCI default |
| `versioning` | `Disabled`, `Enabled`, or `Suspended` | OCI default |
| `object_events_enabled` | `bool` | OCI default |
| `lifecycle_rules` | Map of [lifecycle rule objects](#lifecycle-rule) | `{}` |

### Lifecycle rule

Use only the attributes listed below. Unknown rule attributes fail validation.

| Attribute | Type | Default |
|-----------|------|---------|
| `action` | `ARCHIVE`, `INFREQUENT_ACCESS`, `DELETE`, or `ABORT` | Required |
| `age_in_days` | Positive whole number | Required |
| `target` | `objects`, `previous-object-versions`, or `multipart-uploads` | `multipart-uploads` for `ABORT`, `objects` for other actions |
| `inclusion_prefixes` | Set of non-empty strings | `[]` |
| `is_enabled` | `bool` | `true` |

## Outputs

| Name | Description |
|------|-------------|
| `buckets` | Map keyed by configuration key. Each value contains the bucket OCID as `id`, along with `name`, `namespace`, and `compartment_id`. Use the bucket name and namespace in Object Storage requests. |
