## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.3.0 |
| <a name="requirement_oci"></a> [oci](#requirement\_oci) | >= 6.29.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_oci"></a> [oci](#provider\_oci) | >= 6.29.0 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_configuration"></a> [configuration](#module\_configuration) | ./modules/configuration | n/a |

## Resources

| Name | Type |
| ---- | ---- |
| [oci_objectstorage_bucket.these](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/objectstorage_bucket) | resource |
| [oci_objectstorage_object_lifecycle_policy.these](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/objectstorage_object_lifecycle_policy) | resource |
| [oci_objectstorage_namespace.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/data-sources/objectstorage_namespace) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_compartments_dependency"></a> [compartments\_dependency](#input\_compartments\_dependency) | Existing compartments keyed by the logical names used in the bucket configuration. | `map(object({ id = string }))` | `{}` | no |
| <a name="input_kms_dependency"></a> [kms\_dependency](#input\_kms\_dependency) | Existing Vault keys keyed by the logical names used in the bucket configuration. | `map(object({ id = string }))` | `{}` | no |
| <a name="input_object_storage_configuration"></a> [object\_storage\_configuration](#input\_object\_storage\_configuration) | Buckets keyed by logical name, with optional compartment, Vault key and tag defaults. See the [configuration schema](./modules/configuration/main.tf). | `any` | `null` | no |
| <a name="input_tenancy_ocid"></a> [tenancy\_ocid](#input\_tenancy\_ocid) | OCID of the tenancy that owns the Object Storage namespace. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_buckets"></a> [buckets](#output\_buckets) | Buckets keyed by configuration key, with their OCID, name, namespace, and compartment OCID. |
